import 'package:flutter/material.dart';

import '../../../../config/theme/app_colors.dart';
import '../../../../config/theme/app_theme.dart';
import '../../../../core/services/audio_player_service.dart';

/// Sleek neon-styled on-screen game controls.
///
/// Layout (landscape-like, bottom of screen):
/// ```
///          [Rotate]
///  [Left]  [Hard Drop]  [Right]
///          [Soft Drop]
/// ```
class GameControlsWidget extends StatelessWidget {
  const GameControlsWidget({
    super.key,
    required this.onLeft,
    required this.onRight,
    required this.onRotate,
    required this.onSoftDrop,
    required this.onHardDrop,
  });

  final VoidCallback onLeft;
  final VoidCallback onRight;
  final VoidCallback onRotate;
  final VoidCallback onSoftDrop;
  final VoidCallback onHardDrop;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          // ── Left cluster: directional ────────────────────────────────
          Row(
            children: [
              _ControlButton(
                icon: Icons.chevron_left_rounded,
                color: AppColors.neonCyan,
                onTap: () {
                  AudioPlayerService().playGameControl();
                  onLeft();
                },
                size: 52,
              ),
              const SizedBox(width: 12),
              _ControlButton(
                icon: Icons.chevron_right_rounded,
                color: AppColors.neonCyan,
                onTap: () {
                  AudioPlayerService().playGameControl();
                  onRight();
                },
                size: 52,
              ),
            ],
          ),

          // ── Centre: drop buttons ────────────────────────────────────
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _ControlButton(
                icon: Icons.arrow_downward_rounded,
                color: AppColors.neonOrange,
                onTap: () {
                  AudioPlayerService().playGameControl();
                  onSoftDrop();
                },
                size: 46,
              ),
              const SizedBox(height: 8),
              _ControlButton(
                icon: Icons.vertical_align_bottom_rounded,
                color: AppColors.neonMagenta,
                onTap: onHardDrop,
                size: 46,
                label: 'DROP',
              ),
            ],
          ),

          // ── Right: rotate ────────────────────────────────────────────
          _ControlButton(
            icon: Icons.rotate_right_rounded,
            color: AppColors.neonLime,
            onTap: () {
              AudioPlayerService().playGameControl();
              onRotate();
            },
            size: 56,
          ),
        ],
      ),
    );
  }
}

// ═══════════════════════════════════════════════════════════════════════════
//  Single Control Button
// ═══════════════════════════════════════════════════════════════════════════

class _ControlButton extends StatefulWidget {
  const _ControlButton({
    required this.icon,
    required this.color,
    required this.onTap,
    this.size = 52,
    this.label,
  });

  final IconData icon;
  final Color color;
  final VoidCallback onTap;
  final double size;
  final String? label;

  @override
  State<_ControlButton> createState() => _ControlButtonState();
}

class _ControlButtonState extends State<_ControlButton> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final color = widget.color;

    return GestureDetector(
      onTapDown: (_) => setState(() => _pressed = true),
      onTapUp: (_) {
        setState(() => _pressed = false);
        widget.onTap();
      },
      onTapCancel: () => setState(() => _pressed = false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 80),
        width: widget.size,
        height: widget.label != null ? widget.size + 14 : widget.size,
        decoration: BoxDecoration(
          color: color.withValues(alpha: _pressed ? 0.2 : 0.06),
          shape: widget.label != null ? BoxShape.rectangle : BoxShape.circle,
          borderRadius: widget.label != null
              ? BorderRadius.circular(widget.size * 0.3)
              : null,
          border: Border.all(
            color: color.withValues(alpha: _pressed ? 0.9 : 0.5),
            width: 1.5,
          ),
          boxShadow: _pressed
              ? AppTheme.neonGlow(color, intensity: 1.2, blurRadius: 16)
              : AppTheme.neonGlowSubtle(color),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              widget.icon,
              color: color,
              size: widget.size * 0.45,
            ),
            if (widget.label != null) ...[
              const SizedBox(height: 1),
              Text(
                widget.label!,
                style: TextStyle(
                  color: color,
                  fontSize: 8,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 1.5,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
