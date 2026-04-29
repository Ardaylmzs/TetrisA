import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../config/theme/app_colors.dart';
import '../../../../config/theme/app_theme.dart';
import '/core/models/tetromino.dart';

/// A compact neon-glowing panel that previews the next [Tetromino].
class NextPieceWidget extends StatelessWidget {
  const NextPieceWidget({super.key, required this.piece});

  final Tetromino piece;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: AppColors.neonCyan.withValues(alpha: 0.25),
        ),
        boxShadow: AppTheme.neonGlowSubtle(AppColors.neonCyan),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            'NEXT',
            style: GoogleFonts.orbitron(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: AppColors.textSecondary,
              letterSpacing: 3,
            ),
          ),
          const SizedBox(height: 10),
          SizedBox(
            width: 72,
            height: 72,
            child: CustomPaint(
              painter: _NextPiecePainter(piece: piece),
            ),
          ),
        ],
      ),
    );
  }
}

class _NextPiecePainter extends CustomPainter {
  _NextPiecePainter({required this.piece});

  final Tetromino piece;

  @override
  void paint(Canvas canvas, Size size) {
    final cells = piece.cells(0);
    if (cells.isEmpty) return;

    // Find bounding box of the cells
    int minR = cells[0].$1, maxR = cells[0].$1;
    int minC = cells[0].$2, maxC = cells[0].$2;
    for (final (r, c) in cells) {
      if (r < minR) minR = r;
      if (r > maxR) maxR = r;
      if (c < minC) minC = c;
      if (c > maxC) maxC = c;
    }

    final pieceW = maxC - minC + 1;
    final pieceH = maxR - minR + 1;
    final cellSize = (size.width / 4).clamp(0.0, size.height / 4);

    // Centre the piece
    final offsetX = (size.width - pieceW * cellSize) / 2;
    final offsetY = (size.height - pieceH * cellSize) / 2;

    final color = piece.color;

    for (final (r, c) in cells) {
      final x = offsetX + (c - minC) * cellSize;
      final y = offsetY + (r - minR) * cellSize;
      final rect = Rect.fromLTWH(x + 1, y + 1, cellSize - 2, cellSize - 2);
      final rrect = RRect.fromRectAndRadius(rect, const Radius.circular(3));

      // Glow
      canvas.drawRRect(
        rrect.inflate(1.5),
        Paint()
          ..color = color.withValues(alpha: 0.4)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4),
      );
      // Fill
      canvas.drawRRect(rrect, Paint()..color = color.withValues(alpha: 0.85));
      // Highlight
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(x + 2, y + 2, cellSize * 0.35, cellSize * 0.2),
          const Radius.circular(1),
        ),
        Paint()..color = Colors.white.withValues(alpha: 0.25),
      );
    }
  }

  @override
  bool shouldRepaint(_NextPiecePainter old) => old.piece != piece;
}
