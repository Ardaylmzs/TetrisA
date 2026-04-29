import 'dart:ui' show Color;

import 'package:equatable/equatable.dart';

import '/core/models/tetromino.dart';

/// Snapshot of in-flight piece position used by the UI.
class ActivePiece extends Equatable {
  const ActivePiece({
    required this.type,
    required this.originRow,
    required this.originCol,
    required this.rotation,
  });

  final Tetromino type;
  final int originRow;
  final int originCol;
  final int rotation;

  /// Returns a copy with optional overrides.
  ActivePiece copyWith({
    Tetromino? type,
    int? originRow,
    int? originCol,
    int? rotation,
  }) {
    return ActivePiece(
      type: type ?? this.type,
      originRow: originRow ?? this.originRow,
      originCol: originCol ?? this.originCol,
      rotation: rotation ?? this.rotation,
    );
  }

  @override
  List<Object?> get props => [type, originRow, originCol, rotation];
}

/// States emitted by [GameBloc].
sealed class GameState extends Equatable {
  const GameState();

  @override
  List<Object?> get props => [];
}

/// No game started yet.
final class GameInitial extends GameState {
  const GameInitial();
}

/// The game is actively running.
final class GamePlaying extends GameState {
  const GamePlaying({
    required this.board,
    required this.activePiece,
    required this.nextPiece,
    required this.score,
    required this.level,
    required this.linesCleared,
  });

  /// Current locked-cell colours (`null` = empty).
  final List<List<Color?>> board;

  /// The piece currently falling.
  final ActivePiece activePiece;

  /// The next piece in the queue (shown in the preview panel).
  final Tetromino nextPiece;

  /// Accumulated score.
  final int score;

  /// Current level (1-based).
  final int level;

  /// Total lines cleared so far.
  final int linesCleared;

  GamePlaying copyWith({
    List<List<Color?>>? board,
    ActivePiece? activePiece,
    Tetromino? nextPiece,
    int? score,
    int? level,
    int? linesCleared,
  }) {
    return GamePlaying(
      board: board ?? this.board,
      activePiece: activePiece ?? this.activePiece,
      nextPiece: nextPiece ?? this.nextPiece,
      score: score ?? this.score,
      level: level ?? this.level,
      linesCleared: linesCleared ?? this.linesCleared,
    );
  }

  @override
  List<Object?> get props =>
      [board, activePiece, nextPiece, score, level, linesCleared];
}

/// Game is paused.
final class GamePausedState extends GameState {
  const GamePausedState({
    required this.board,
    required this.activePiece,
    required this.nextPiece,
    required this.score,
    required this.level,
    required this.linesCleared,
  });

  final List<List<Color?>> board;
  final ActivePiece activePiece;
  final Tetromino nextPiece;
  final int score;
  final int level;
  final int linesCleared;

  @override
  List<Object?> get props =>
      [board, activePiece, nextPiece, score, level, linesCleared];
}

/// The game ended.
final class GameOver extends GameState {
  const GameOver({
    required this.board,
    required this.finalScore,
    required this.level,
    required this.linesCleared,
  });

  final List<List<Color?>> board;
  final int finalScore;
  final int level;
  final int linesCleared;

  @override
  List<Object?> get props => [board, finalScore, level, linesCleared];
}
