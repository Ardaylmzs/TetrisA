import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../../core/constants.dart';
import '../../../../config/theme/app_colors.dart';
import '../../block/game_state.dart';
import '/core/models/board_model.dart';

/// Renders the 10 × 20 Tetris grid with intense neon glow effects,
/// ghost-piece preview, and line-clear particle bursts.
class GameBoardWidget extends StatefulWidget {
  const GameBoardWidget({
    super.key,
    required this.board,
    required this.activePiece,
  });

  /// Locked-cell colour grid (`null` = empty).
  final List<List<Color?>> board;

  /// The currently falling piece.
  final ActivePiece activePiece;

  @override
  State<GameBoardWidget> createState() => _GameBoardWidgetState();
}

class _GameBoardWidgetState extends State<GameBoardWidget>
    with TickerProviderStateMixin {
  // ── Screen-shake on line clear ──────────────────────────────────────────
  late final AnimationController _shakeController;
  late final Animation<double> _shakeAnim;

  // ── Particle burst on line clear ────────────────────────────────────────
  late final AnimationController _particleController;
  List<_Particle> _particles = [];
  int _prevLinesHash = 0;

  @override
  void initState() {
    super.initState();

    _shakeController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 350),
    );
    _shakeAnim = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(parent: _shakeController, curve: Curves.elasticIn),
    );

    _particleController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );

    _prevLinesHash = _boardHash(widget.board);
  }

  @override
  void didUpdateWidget(covariant GameBoardWidget oldWidget) {
    super.didUpdateWidget(oldWidget);

    final newHash = _boardHash(widget.board);
    if (newHash != _prevLinesHash) {
      // Detect cleared rows by comparing locked-cell count decrease
      final oldFilled = _filledCount(oldWidget.board);
      final newFilled = _filledCount(widget.board);
      if (newFilled < oldFilled) {
        _triggerLineClearEffects();
      }
      _prevLinesHash = newHash;
    }
  }

  void _triggerLineClearEffects() {
    // Screen shake
    _shakeController.forward(from: 0);

    // Particle burst
    final rng = math.Random();
    _particles = List.generate(40, (_) => _Particle.random(rng));
    _particleController.forward(from: 0);
  }

  @override
  void dispose() {
    _shakeController.dispose();
    _particleController.dispose();
    super.dispose();
  }

  // ─────────────────────────── Build ──────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: Listenable.merge([_shakeAnim, _particleController]),
      builder: (context, child) {
        // Shake offset
        final shakeVal = _shakeController.isAnimating ? _shakeAnim.value : 0.0;
        final shakeOffset = Offset(
          math.sin(shakeVal * math.pi * 6) * 4 * (1 - shakeVal),
          math.cos(shakeVal * math.pi * 4) * 2 * (1 - shakeVal),
        );

        return Transform.translate(
          offset: shakeOffset,
          child: AspectRatio(
            aspectRatio: GameConstants.columns / GameConstants.rows,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: Stack(
                children: [
                  // Main board
                  CustomPaint(
                    size: Size.infinite,
                    painter: _BoardPainter(
                      board: widget.board,
                      activePiece: widget.activePiece,
                      ghostRow: _computeGhostRow(),
                    ),
                  ),
                  // Particle overlay
                  if (_particleController.isAnimating)
                    CustomPaint(
                      size: Size.infinite,
                      painter: _ParticlePainter(
                        particles: _particles,
                        progress: _particleController.value,
                      ),
                    ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  // ─────────────────────── Ghost Row Calc ─────────────────────────────────

  int _computeGhostRow() {
    final ap = widget.activePiece;
    int ghostRow = ap.originRow;

    while (true) {
      final next = ghostRow + 1;
      final cells = BoardModel.absoluteCells(
        ap.type,
        originRow: next,
        originCol: ap.originCol,
        rotation: ap.rotation,
      );

      bool valid = true;
      for (final (r, c) in cells) {
        if (r < 0 || r >= GameConstants.totalRows ||
            c < 0 || c >= GameConstants.columns) {
          valid = false;
          break;
        }
        if (widget.board[r][c] != null) {
          valid = false;
          break;
        }
      }
      if (!valid) break;
      ghostRow = next;
    }

    return ghostRow;
  }

  // ─────────────────────── Helpers ────────────────────────────────────────

  int _boardHash(List<List<Color?>> board) {
    int hash = 0;
    for (int r = 0; r < board.length; r++) {
      for (int c = 0; c < board[r].length; c++) {
        if (board[r][c] != null) hash ^= (r * 31 + c * 17);
      }
    }
    return hash;
  }

  int _filledCount(List<List<Color?>> board) {
    int count = 0;
    for (final row in board) {
      for (final cell in row) {
        if (cell != null) count++;
      }
    }
    return count;
  }
}

// ═══════════════════════════════════════════════════════════════════════════
//  Board Painter
// ═══════════════════════════════════════════════════════════════════════════

class _BoardPainter extends CustomPainter {
  _BoardPainter({
    required this.board,
    required this.activePiece,
    required this.ghostRow,
  });

  final List<List<Color?>> board;
  final ActivePiece activePiece;
  final int ghostRow;

  @override
  void paint(Canvas canvas, Size size) {
    final cellW = size.width / GameConstants.columns;
    final cellH = size.height / GameConstants.rows;

    // ── Background ────────────────────────────────────────────────────────
    canvas.drawRect(
      Offset.zero & size,
      Paint()..color = AppColors.background,
    );

    // ── Grid lines ────────────────────────────────────────────────────────
    final gridPaint = Paint()
      ..color = AppColors.gridLine
      ..strokeWidth = 0.5;

    for (int c = 1; c < GameConstants.columns; c++) {
      final x = c * cellW;
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), gridPaint);
    }
    for (int r = 1; r < GameConstants.rows; r++) {
      final y = r * cellH;
      canvas.drawLine(Offset(0, y), Offset(size.width, y), gridPaint);
    }

    // ── Locked blocks ─────────────────────────────────────────────────────
    for (int r = GameConstants.bufferRows; r < GameConstants.totalRows; r++) {
      for (int c = 0; c < GameConstants.columns; c++) {
        final color = board[r][c];
        if (color != null) {
          _drawNeonBlock(
            canvas,
            c * cellW,
            (r - GameConstants.bufferRows) * cellH,
            cellW,
            cellH,
            color,
          );
        }
      }
    }

    // ── Ghost piece ───────────────────────────────────────────────────────
    final ghostCells = BoardModel.absoluteCells(
      activePiece.type,
      originRow: ghostRow,
      originCol: activePiece.originCol,
      rotation: activePiece.rotation,
    );
    for (final (r, c) in ghostCells) {
      if (r < GameConstants.bufferRows) continue;
      final visRow = r - GameConstants.bufferRows;
      _drawGhostBlock(
        canvas,
        c * cellW,
        visRow * cellH,
        cellW,
        cellH,
        activePiece.type.color,
      );
    }

    // ── Active piece ──────────────────────────────────────────────────────
    final activeCells = BoardModel.absoluteCells(
      activePiece.type,
      originRow: activePiece.originRow,
      originCol: activePiece.originCol,
      rotation: activePiece.rotation,
    );
    for (final (r, c) in activeCells) {
      if (r < GameConstants.bufferRows) continue;
      final visRow = r - GameConstants.bufferRows;
      _drawNeonBlock(
        canvas,
        c * cellW,
        visRow * cellH,
        cellW,
        cellH,
        activePiece.type.color,
      );
    }

    // ── Board border glow ─────────────────────────────────────────────────
    final borderRect = Offset.zero & size;
    final borderPaint = Paint()
      ..color = AppColors.neonCyan.withValues(alpha: 0.3)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;
    canvas.drawRRect(
      RRect.fromRectAndRadius(borderRect, const Radius.circular(6)),
      borderPaint,
    );
  }

  /// Draws a single block with solid fill and simple border.
  void _drawNeonBlock(
    Canvas canvas,
    double x,
    double y,
    double w,
    double h,
    Color color,
  ) {
    final rect = Rect.fromLTWH(x + 1, y + 1, w - 2, h - 2);
    final rrect = RRect.fromRectAndRadius(rect, const Radius.circular(3));

    // Solid fill
    canvas.drawRRect(
      rrect,
      Paint()..color = color.withValues(alpha: 0.9),
    );

    // Simple border
    canvas.drawRRect(
      rrect,
      Paint()
        ..color = Colors.white.withValues(alpha: 0.2)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1,
    );
  }

  /// Draws a translucent ghost block.
  void _drawGhostBlock(
    Canvas canvas,
    double x,
    double y,
    double w,
    double h,
    Color color,
  ) {
    final rect = Rect.fromLTWH(x + 1, y + 1, w - 2, h - 2);
    final rrect = RRect.fromRectAndRadius(rect, const Radius.circular(3));

    // Faint fill
    canvas.drawRRect(
      rrect,
      Paint()..color = color.withValues(alpha: 0.12),
    );

    // Dashed border
    canvas.drawRRect(
      rrect,
      Paint()
        ..color = color.withValues(alpha: 0.35)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1,
    );
  }

  @override
  bool shouldRepaint(_BoardPainter old) => true;
}

// ═══════════════════════════════════════════════════════════════════════════
//  Line-Clear Particle Burst
// ═══════════════════════════════════════════════════════════════════════════

class _Particle {
  _Particle({
    required this.x,
    required this.y,
    required this.vx,
    required this.vy,
    required this.radius,
    required this.color,
  });

  factory _Particle.random(math.Random rng) {
    const colors = [
      AppColors.neonCyan,
      AppColors.neonMagenta,
      AppColors.neonLime,
      AppColors.neonYellow,
    ];
    return _Particle(
      x: rng.nextDouble(),
      y: 0.3 + rng.nextDouble() * 0.4,
      vx: (rng.nextDouble() - 0.5) * 2,
      vy: (rng.nextDouble() - 0.5) * 2,
      radius: 1.5 + rng.nextDouble() * 3,
      color: colors[rng.nextInt(colors.length)],
    );
  }

  final double x, y, vx, vy, radius;
  final Color color;
}

class _ParticlePainter extends CustomPainter {
  _ParticlePainter({required this.particles, required this.progress});

  final List<_Particle> particles;
  final double progress;

  @override
  void paint(Canvas canvas, Size size) {
    final alpha = (1 - progress).clamp(0.0, 1.0);

    for (final p in particles) {
      final px = (p.x + p.vx * progress) * size.width;
      final py = (p.y + p.vy * progress) * size.height;
      final paint = Paint()
        ..color = p.color.withValues(alpha: alpha * 0.8);
      canvas.drawCircle(Offset(px, py), p.radius * (1 - progress * 0.5), paint);
    }
  }

  @override
  bool shouldRepaint(_ParticlePainter old) => old.progress != progress;
}
