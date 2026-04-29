import 'dart:async';
import 'dart:math' as math;
import 'dart:ui' show Color;
import '../../../core/services/firestore_service.dart'; // Yol senin projene göre hafif farklılık gösterebilir
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/constants.dart';
import '../../../core/services/audio_player_service.dart';
import '../../../core/models/board_model.dart';
import '../../../core/models/tetromino.dart';
import 'game_event.dart';
import 'game_state.dart';

/// Core game BLoC.
///
/// Manages the gravity timer, piece movement / rotation,
/// line clearing, scoring, and level progression.
class GameBloc extends Bloc<GameEvent, GameState> {
  final AudioPlayerService _audio = AudioPlayerService();
  GameBloc() : super(const GameInitial()) {
    on<GameStarted>(_onStarted);
    on<GameTick>(_onTick);
    on<PieceMoved>(_onMoved);
    on<PieceRotated>(_onRotated);
    on<PieceHardDropped>(_onHardDrop);
    on<GamePaused>(_onPaused);
    on<GameResumed>(_onResumed);
    on<GameReset>(_onReset);
  }

  final math.Random _rng = math.Random();
  BoardModel _board = BoardModel();
  Timer? _ticker;

  // ─────────────────────── Lifecycle ──────────────────────────────────────

  @override
  Future<void> close() {
    _ticker?.cancel();
    return super.close();
  }

  // ─────────────────────── Event Handlers ─────────────────────────────────

  void _onStarted(GameStarted event, Emitter<GameState> emit) {
    _board = BoardModel();
    final first = _randomPiece();
    final next = _randomPiece();
    final active = _spawnPiece(first);

    _startTicker(1);

    emit(GamePlaying(
      board: _snapshotBoard(),
      activePiece: active,
      nextPiece: next,
      score: 0,
      level: 1,
      linesCleared: 0,
    ));
  }

  // ── Gravity tick ───────────────────────────────────────────────────────

  void _onTick(GameTick event, Emitter<GameState> emit) {
    final s = state;
    if (s is! GamePlaying) return;

    final moved = s.activePiece.copyWith(
      originRow: s.activePiece.originRow + 1,
    );

    if (_board.isValidPlacement(_absoluteCells(moved))) {
      emit(s.copyWith(activePiece: moved));
    } else {
      // Can't move down → lock & spawn next
      _lockAndAdvance(s, emit);
    }
  }

  // ── Movement ───────────────────────────────────────────────────────────

  void _onMoved(PieceMoved event, Emitter<GameState> emit) {
    final s = state;
    if (s is! GamePlaying) return;

    final ap = s.activePiece;
    late final ActivePiece candidate;

    switch (event.direction) {
      case MoveDirection.left:
        candidate = ap.copyWith(originCol: ap.originCol - 1);
      case MoveDirection.right:
        candidate = ap.copyWith(originCol: ap.originCol + 1);
      case MoveDirection.down:
        candidate = ap.copyWith(originRow: ap.originRow + 1);
    }

    if (_board.isValidPlacement(_absoluteCells(candidate))) {
      var newScore = s.score;
      if (event.direction == MoveDirection.down) {
        newScore += GameConstants.softDropScore;
      }
      emit(s.copyWith(activePiece: candidate, score: newScore));
    } else if (event.direction == MoveDirection.down) {
      // Tried to soft-drop but blocked → lock
      _lockAndAdvance(s, emit);
    }
  }

  // ── Rotation ───────────────────────────────────────────────────────────

  void _onRotated(PieceRotated event, Emitter<GameState> emit) {
    final s = state;
    if (s is! GamePlaying) return;

    final ap = s.activePiece;
    final newRotation = (ap.rotation + 1) % ap.type.rotationCount;
    final candidate = ap.copyWith(rotation: newRotation);

    // Basic rotation
    if (_board.isValidPlacement(_absoluteCells(candidate))) {
      emit(s.copyWith(activePiece: candidate));
      return;
    }

    // Wall-kick: try ±1 and ±2 column offsets
    for (final offset in const [1, -1, 2, -2]) {
      final kicked = candidate.copyWith(originCol: ap.originCol + offset);
      if (_board.isValidPlacement(_absoluteCells(kicked))) {
        emit(s.copyWith(activePiece: kicked));
        return;
      }
    }
    // If nothing works, rotation is denied (no state change).
  }

  // ── Hard Drop ──────────────────────────────────────────────────────────

  void _onHardDrop(PieceHardDropped event, Emitter<GameState> emit) {
    final s = state;
    if (s is! GamePlaying) return;

    var ap = s.activePiece;
    int dropDistance = 0;

    while (true) {
      final lower = ap.copyWith(originRow: ap.originRow + 1);
      if (!_board.isValidPlacement(_absoluteCells(lower))) break;
      ap = lower;
      dropDistance++;
    }

    final newScore = s.score + dropDistance * GameConstants.hardDropScore;

    // 🔊 Hard-drop lock SFX
    _audio.playBlockDrop();

    _lockAndAdvance(
      s.copyWith(activePiece: ap, score: newScore),
      emit,
    );
  }

  // ── Pause / Resume ─────────────────────────────────────────────────────

  void _onPaused(GamePaused event, Emitter<GameState> emit) {
    final s = state;
    if (s is! GamePlaying) return;

    _ticker?.cancel();

    emit(GamePausedState(
      board: s.board,
      activePiece: s.activePiece,
      nextPiece: s.nextPiece,
      score: s.score,
      level: s.level,
      linesCleared: s.linesCleared,
    ));
  }

  void _onResumed(GameResumed event, Emitter<GameState> emit) {
    final s = state;
    if (s is! GamePausedState) return;

    _startTicker(s.level);

    emit(GamePlaying(
      board: s.board,
      activePiece: s.activePiece,
      nextPiece: s.nextPiece,
      score: s.score,
      level: s.level,
      linesCleared: s.linesCleared,
    ));
  }

  // ── Reset ──────────────────────────────────────────────────────────────

  void _onReset(GameReset event, Emitter<GameState> emit) {
    _ticker?.cancel();
    _board.reset();
    emit(const GameInitial());
  }

  // ═══════════════════════════════════════════════════════════════════════
  //  Private helpers
  // ═══════════════════════════════════════════════════════════════════════

  /// Lock the current piece, clear lines, update score/level, spawn next.
  void _lockAndAdvance(GamePlaying s, Emitter<GameState> emit) {
    final ap = s.activePiece;

    // Lock the piece into the board
    _board.lockPiece(
      ap.type,
      originRow: ap.originRow,
      originCol: ap.originCol,
      rotation: ap.rotation,
    );

    // 🔊 Piece locked into grid
    _audio.playBlockDrop();

    // Clear full rows
    final cleared = _board.clearFullRows();
    final totalLines = s.linesCleared + cleared;
    final newLevel = (totalLines ~/ GameConstants.linesPerLevel) + 1;
    final lineScore =
        GameConstants.scoreForLines(cleared, level: s.level);
    final newScore = s.score + lineScore;

    // 🔊 Line-clear + explosion SFX
    if (cleared > 0) {
      _audio.playLineClear();
      _audio.playExplosion();
    }

    // 🔊 Level-up SFX
    if (newLevel != s.level) {
      _audio.playLevelUp();
    }

    // Check game over
    if (_board.isTopOut) {
      _ticker?.cancel();

      // 🔊 Game over audio
      _audio.stopBGM();
      _audio.playGameOver();

      FirestoreService().saveGameScore(newScore);

      emit(GameOver(
        board: _snapshotBoard(),
        finalScore: newScore,
        level: newLevel,
        linesCleared: totalLines,
      ));
      return;
    }

    // Spawn next piece
    final nextActive = _spawnPiece(s.nextPiece);
    final newNext = _randomPiece();

    // Adjust ticker speed if level changed
    if (newLevel != s.level) {
      _startTicker(newLevel);
    }

    // Check if the freshly spawned piece is already blocked → game over
    if (!_board.isValidPlacement(_absoluteCells(nextActive))) {
      _ticker?.cancel();

      // 🔊 Game over audio
      _audio.stopBGM();
      _audio.playGameOver();

      FirestoreService().saveGameScore(newScore);

      emit(GameOver(
        board: _snapshotBoard(),
        finalScore: newScore,
        level: newLevel,
        linesCleared: totalLines,
      ));
      return;
    }

    emit(GamePlaying(
      board: _snapshotBoard(),
      activePiece: nextActive,
      nextPiece: newNext,
      score: newScore,
      level: newLevel,
      linesCleared: totalLines,
    ));
  }

  /// Creates a new [ActivePiece] at the top-centre of the board.
  ActivePiece _spawnPiece(Tetromino type) {
    return ActivePiece(
      type: type,
      originRow: GameConstants.bufferRows, // first visible row
      originCol: GameConstants.columns ~/ 2,
      rotation: 0,
    );
  }

  /// Returns a random [Tetromino].
  Tetromino _randomPiece() {
    return Tetromino.values[_rng.nextInt(Tetromino.values.length)];
  }

  /// Deep-copies the current board grid for immutable state emission.
  List<List<Color?>> _snapshotBoard() {
    return [for (final row in _board.grid) [...row]];
  }

  /// Resolves absolute cell positions for an [ActivePiece].
  List<(int, int)> _absoluteCells(ActivePiece ap) {
    return BoardModel.absoluteCells(
      ap.type,
      originRow: ap.originRow,
      originCol: ap.originCol,
      rotation: ap.rotation,
    );
  }

  /// (Re)starts the gravity ticker at the given [level]'s speed.
  void _startTicker(int level) {
    _ticker?.cancel();
    final ms = GameConstants.tickMsForLevel(level);
    _ticker = Timer.periodic(
      Duration(milliseconds: ms),
      (_) => add(const GameTick()),
    );
  }
}
