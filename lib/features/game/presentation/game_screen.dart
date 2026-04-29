import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../../config/theme/app_colors.dart';
import '../../../config/theme/app_theme.dart';
import '/features/menu/presentation/widgets/neon_button.dart';
import '../../leaderboard/block/leaderboard_bloc.dart';
import '/core/models/score_entry.dart';
import '../block/game_bloc.dart';
import '../block/game_event.dart';
import '../block/game_state.dart';
import 'widgets/game_board_widget.dart';
import 'widgets/game_controls_widget.dart';
import 'widgets/next_piece_widget.dart';
import 'widgets/score_bar_widget.dart';

/// The main gameplay screen.
///
/// Lays out [ScoreBarWidget] (top), [GameBoardWidget] + [NextPieceWidget]
/// (centre), and [GameControlsWidget] (bottom), all driven by [GameBloc].
class GameScreen extends StatefulWidget {
  const GameScreen({super.key});

  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen> {
  late final GameBloc _gameBloc;

  @override
  void initState() {
    super.initState();
    _gameBloc = GameBloc()..add(const GameStarted());
  }

  @override
  void dispose() {
    _gameBloc.close();
    super.dispose();
  }

  // ─────────────────────────── Build ──────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    return BlocProvider.value(
      value: _gameBloc,
      child: Scaffold(
        backgroundColor: AppColors.background,
        body: SafeArea(
          child: BlocConsumer<GameBloc, GameState>(
            listener: (context, state) {
              if (state is GameOver) {
                _showGameOverDialog(context, state);
              }
            },
            builder: (context, state) {
              return Column(
                children: [
                  // ── Top bar: back + pause + score ────────────────────────
                  _buildTopBar(context, state),
                  const SizedBox(height: 4),

                  // ── Score bar ────────────────────────────────────────────
                  if (state is GamePlaying)
                    ScoreBarWidget(
                      score: state.score,
                      level: state.level,
                      linesCleared: state.linesCleared,
                    )
                  else if (state is GamePausedState)
                    ScoreBarWidget(
                      score: state.score,
                      level: state.level,
                      linesCleared: state.linesCleared,
                    )
                  else if (state is GameOver)
                    ScoreBarWidget(
                      score: state.finalScore,
                      level: state.level,
                      linesCleared: state.linesCleared,
                    ),

                  const SizedBox(height: 8),

                  // ── Centre: board + next piece ───────────────────────────
                  Expanded(child: _buildCentreArea(state)),

                  const SizedBox(height: 8),

                  // ── Controls ─────────────────────────────────────────────
                  if (state is GamePlaying)
                    GameControlsWidget(
                      onLeft: () => _gameBloc
                          .add(const PieceMoved(MoveDirection.left)),
                      onRight: () => _gameBloc
                          .add(const PieceMoved(MoveDirection.right)),
                      onSoftDrop: () => _gameBloc
                          .add(const PieceMoved(MoveDirection.down)),
                      onHardDrop: () =>
                          _gameBloc.add(const PieceHardDropped()),
                      onRotate: () =>
                          _gameBloc.add(const PieceRotated()),
                    ),

                  // ── Paused overlay controls ──────────────────────────────
                  if (state is GamePausedState) _buildPausedControls(context),

                  const SizedBox(height: 12),
                ],
              );
            },
          ),
        ),
      ),
    );
  }

  // ─────────────────────── Top Bar ────────────────────────────────────────

  Widget _buildTopBar(BuildContext context, GameState state) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 8, 8, 0),
      child: Row(
        children: [
          // Back / exit
          IconButton(
            icon: const Icon(Icons.arrow_back_ios_rounded, size: 20),
            color: AppColors.neonCyan,
            onPressed: () {
              _gameBloc.add(const GameReset());
              context.go('/');
            },
          ),
          const Spacer(),
          // Title
          Text(
            'TETRIS',
            style: GoogleFonts.orbitron(
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: AppColors.neonCyan.withValues(alpha: 0.7),
              letterSpacing: 4,
            ),
          ),
          const Spacer(),
          // Pause / Resume
          if (state is GamePlaying)
            IconButton(
              icon: const Icon(Icons.pause_rounded, size: 24),
              color: AppColors.neonYellow,
              onPressed: () => _gameBloc.add(const GamePaused()),
            )
          else if (state is GamePausedState)
            IconButton(
              icon: const Icon(Icons.play_arrow_rounded, size: 24),
              color: AppColors.neonLime,
              onPressed: () => _gameBloc.add(const GameResumed()),
            )
          else
            const SizedBox(width: 48),
        ],
      ),
    );
  }

  // ─────────────────────── Centre Area ────────────────────────────────────

  Widget _buildCentreArea(GameState state) {
    if (state is GamePlaying) {
      return _buildGameLayout(
        board: state.board,
        activePiece: state.activePiece,
        nextPiece: state.nextPiece,
      );
    } else if (state is GamePausedState) {
      return Stack(
        children: [
          Opacity(
            opacity: 0.3,
            child: _buildGameLayout(
              board: state.board,
              activePiece: state.activePiece,
              nextPiece: state.nextPiece,
            ),
          ),
          Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.pause_circle_outline_rounded,
                    size: 64, color: AppColors.neonYellow.withValues(alpha: 0.8)),
                const SizedBox(height: 16),
                Text(
                  'PAUSED',
                  style: GoogleFonts.orbitron(
                    fontSize: 28,
                    fontWeight: FontWeight.w700,
                    color: AppColors.neonYellow,
                    letterSpacing: 6,
                    shadows: [
                      Shadow(
                        color: AppColors.neonYellow.withValues(alpha: 0.6),
                        blurRadius: 20,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      );
    } else if (state is GameOver) {
      return Opacity(
        opacity: 0.4,
        child: _buildGameOverBoard(state.board),
      );
    }

    // GameInitial — show nothing
    return const SizedBox.shrink();
  }

  Widget _buildGameLayout({
    required List<List<Color?>> board,
    required ActivePiece activePiece,
    required dynamic nextPiece,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Board (takes most of the space)
          Expanded(
            flex: 5,
            child: RepaintBoundary(
              child: GameBoardWidget(
                board: board,
                activePiece: activePiece,
              ),
            ),
          ),
          const SizedBox(width: 12),
          // Side panel: next piece
          Expanded(
            flex: 2,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                NextPieceWidget(piece: nextPiece),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildGameOverBoard(List<List<Color?>> board) {
    // Show the frozen board with a dummy active-piece (off-screen)
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      child: Center(
        child: AspectRatio(
          aspectRatio: 10 / 20,
          child: CustomPaint(
            size: Size.infinite,
            painter: _FrozenBoardPainter(board: board),
          ),
        ),
      ),
    );
  }

  // ─────────────────── Paused Controls ───────────────────────────────────

  Widget _buildPausedControls(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 40),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          NeonButton(
            label: 'RESUME',
            icon: Icons.play_arrow_rounded,
            color: AppColors.neonLime,
            onTap: () => _gameBloc.add(const GameResumed()),
          ),
          const SizedBox(height: 12),
          NeonButton(
            label: 'QUIT',
            icon: Icons.exit_to_app_rounded,
            color: AppColors.neonMagenta,
            onTap: () {
              _gameBloc.add(const GameReset());
              context.go('/');
            },
          ),
        ],
      ),
    );
  }

  // ─────────────────── Game Over Dialog ──────────────────────────────────

  void _showGameOverDialog(BuildContext context, GameOver state) {
    // 1. Firebase'den aktif oyuncunun adını çek
    final user = FirebaseAuth.instance.currentUser;
    final String playerName = user?.displayName?.toUpperCase() ?? 'GUEST PLAYER';

    showDialog(
      context: context,
      barrierDismissible: false,
      barrierColor: AppColors.overlay,
      builder: (dialogCtx) {
        return Center(
          child: Material(
            color: Colors.transparent,
            child: Container(
              width: 320,
              padding: const EdgeInsets.all(28),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(24),
                border: Border.all(
                  color: AppColors.neonMagenta.withValues(alpha: 0.4),
                  width: 1.5,
                ),
                boxShadow: AppTheme.neonGlow(
                  AppColors.neonMagenta,
                  intensity: 0.7,
                  blurRadius: 40,
                ),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Title
                  Text(
                    'GAME OVER',
                    style: GoogleFonts.orbitron(
                      fontSize: 26,
                      fontWeight: FontWeight.w900,
                      color: AppColors.neonMagenta,
                      letterSpacing: 4,
                      shadows: [
                        Shadow(
                          color: AppColors.neonMagenta.withValues(alpha: 0.6),
                          blurRadius: 20,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),

                  // Stats
                  _statRow('SCORE', '${state.finalScore}', AppColors.neonCyan),
                  const SizedBox(height: 8),
                  _statRow('LEVEL', '${state.level}', AppColors.neonLime),
                  const SizedBox(height: 8),
                  _statRow(
                    'LINES',
                    '${state.linesCleared}',
                    AppColors.neonYellow,
                  ),

                  const SizedBox(height: 24),

                  // ── YENİ: TextField Yerine Gelen "Oyuncu Rozeti" ──
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                    decoration: BoxDecoration(
                      color: AppColors.surfaceVariant.withValues(alpha: 0.3),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: AppColors.neonCyan.withValues(alpha: 0.3),
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.cloud_done_rounded,
                          color: AppColors.neonCyan,
                          size: 20,
                        ),
                        const SizedBox(width: 12),
                        Flexible(
                          child: Text(
                            playerName,
                            style: GoogleFonts.inter(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: AppColors.textPrimary,
                              letterSpacing: 1.5,
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Score synchronized with cloud.',
                    style: GoogleFonts.inter(
                      color: AppColors.textSecondary.withValues(alpha: 0.4),
                      fontSize: 10,
                    ),
                  ),

                  const SizedBox(height: 24),

                  // Play Again
                  NeonButton(
                    label: 'PLAY AGAIN', 
                    icon: Icons.replay_rounded, 
                    color: AppColors.neonCyan,
                    onTap: () {
                      Navigator.of(dialogCtx).pop();
                      _gameBloc.add(const GameStarted());
                    },
                  ),

                  const SizedBox(height: 12),

                  // Back to menu
                  NeonButton(
                    label: 'MAIN MENU',
                    icon: Icons.home_rounded,
                    color: AppColors.neonMagenta,
                    onTap: () {
                      Navigator.of(dialogCtx).pop();
                      _gameBloc.add(const GameReset());
                      context.go('/');
                    },
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _statRow(String label, String value, Color color) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: GoogleFonts.inter(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: AppColors.textSecondary,
            letterSpacing: 2,
          ),
        ),
        Text(
          value,
          style: GoogleFonts.orbitron(
            fontSize: 20,
            fontWeight: FontWeight.w700,
            color: color,
          ),
        ),
      ],
    );
  }
}

// ═══════════════════════════════════════════════════════════════════════════
//  Frozen board painter (game-over background)
// ═══════════════════════════════════════════════════════════════════════════

class _FrozenBoardPainter extends CustomPainter {
  _FrozenBoardPainter({required this.board});

  final List<List<Color?>> board;

  static const _cols = 10;
  static const _rows = 20;
  static const _buffer = 2;

  @override
  void paint(Canvas canvas, Size size) {
    final cellW = size.width / _cols;
    final cellH = size.height / _rows;

    // Background
    canvas.drawRect(
      Offset.zero & size,
      Paint()..color = AppColors.background,
    );

    // Grid
    final gridPaint = Paint()
      ..color = AppColors.gridLine
      ..strokeWidth = 0.5;
    for (int c = 1; c < _cols; c++) {
      final x = c * cellW;
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), gridPaint);
    }
    for (int r = 1; r < _rows; r++) {
      final y = r * cellH;
      canvas.drawLine(Offset(0, y), Offset(size.width, y), gridPaint);
    }

    // Blocks
    for (int r = _buffer; r < _rows + _buffer; r++) {
      if (r >= board.length) break;
      for (int c = 0; c < _cols; c++) {
        if (c >= board[r].length) break;
        final color = board[r][c];
        if (color != null) {
          final rect = Rect.fromLTWH(
            c * cellW + 1,
            (r - _buffer) * cellH + 1,
            cellW - 2,
            cellH - 2,
          );
          final rrect =
              RRect.fromRectAndRadius(rect, const Radius.circular(3));
          canvas.drawRRect(rrect, Paint()..color = color.withValues(alpha: 0.6));
        }
      }
    }
  }

  @override
  bool shouldRepaint(_FrozenBoardPainter old) => false;
}
