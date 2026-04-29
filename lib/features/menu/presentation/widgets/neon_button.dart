import 'package:flutter/material.dart';

import '/config/theme/app_colors.dart';
import '/config/theme/app_theme.dart';

/// A reusable button with an animated neon-glow border.
///
/// The glow [color] pulses gently at rest and intensifies on press.
///
/// ```dart
/// NeonButton(
///   label: 'Play',
///   color: AppColors.neonCyan,
///   onTap: () => context.go('/game'),
/// )
/// ```
class NeonButton extends StatefulWidget {
  const NeonButton({
    super.key,
    required this.label,
    required this.onTap,
    this.color = AppColors.neonCyan,
    this.width = double.infinity,
    this.height = 56,
    this.borderRadius = 16,
    this.icon,
  });

  /// Button label text.
  final String label;

  /// Callback when the button is tapped.
  final VoidCallback onTap;

  /// Neon accent colour for the glow & border.
  final Color color;

  /// Fixed width (defaults to full width).
  final double width;

  /// Fixed height.
  final double height;

  /// Corner radius.
  final double borderRadius;

  /// Optional leading icon.
  final IconData? icon;

  @override
  State<NeonButton> createState() => _NeonButtonState();
}

class _NeonButtonState extends State<NeonButton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _pulseAnim;
  bool _isPressed = false;

  @override
  void initState() {
    super.initState();
    // Subtle idle pulse: intensity oscillates between 0.5 and 1.0
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1800),
    )..repeat(reverse: true);

    _pulseAnim = Tween<double>(begin: 0.5, end: 1.0).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _pulseAnim,
      builder: (context, child) {
        final intensity = _isPressed ? 1.4 : _pulseAnim.value;

        return GestureDetector(
          onTapDown: (_) => setState(() => _isPressed = true),
          onTapUp: (_) {
            setState(() => _isPressed = false);
            widget.onTap();
          },
          onTapCancel: () => setState(() => _isPressed = false),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 120),
            width: widget.width,
            height: widget.height,
            decoration: BoxDecoration(
              color: widget.color.withValues(alpha: _isPressed ? 0.15 : 0.06),
              borderRadius: BorderRadius.circular(widget.borderRadius),
              border: Border.all(
                color: widget.color.withValues(alpha: 0.8),
                width: 1.5,
              ),
              boxShadow: AppTheme.neonGlow(widget.color, intensity: intensity),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              mainAxisSize: MainAxisSize.min,
              children: [
                if (widget.icon != null) ...[
                  Icon(widget.icon, color: widget.color, size: 22),
                  const SizedBox(width: 10),
                ],
                Text(
                  widget.label,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        color: widget.color,
                        letterSpacing: 2,
                        fontWeight: FontWeight.w700,
                      ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
