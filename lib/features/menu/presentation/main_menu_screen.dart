import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../config/theme/app_colors.dart';
import '../../../core/services/audio_player_service.dart';
import '../../menu/presentation/widgets/neon_button.dart';

/// The landing screen of the Tetris app.
///
/// Features an animated neon title, floating background particles,
/// and three navigation buttons (Play, Leaderboard, Settings).
class MainMenuScreen extends StatefulWidget {
  const MainMenuScreen({super.key});

  @override
  State<MainMenuScreen> createState() => _MainMenuScreenState();
}

class _MainMenuScreenState extends State<MainMenuScreen>
    with TickerProviderStateMixin {
  // Title glow pulse
  late final AnimationController _titleController;
  late final Animation<double> _titleGlow;

  // Floating background animation
  late final AnimationController _bgController;

  // Stagger entrance for buttons
  late final AnimationController _entranceController;
  late final Animation<double> _btn1Anim;
  late final Animation<double> _btn2Anim;
  late final Animation<double> _btn3Anim;

  // Random particles
  late final List<_Particle> _particles;

  @override
  void initState() {
    super.initState();

    // ── Title glow ────────────────────────────────────────────────────────
    _titleController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2400),
    )..repeat(reverse: true);

    _titleGlow = Tween<double>(begin: 0.4, end: 1.0).animate(
      CurvedAnimation(parent: _titleController, curve: Curves.easeInOut),
    );

    // ── Background particles ──────────────────────────────────────────────
    _bgController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 20),
    )..repeat();

    final rng = math.Random(42);
    _particles = List.generate(30, (_) => _Particle.random(rng));

    // ── Staggered button entrance ─────────────────────────────────────────
    _entranceController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    )..forward();

    _btn1Anim = CurvedAnimation(
      parent: _entranceController,
      curve: const Interval(0.0, 0.5, curve: Curves.easeOut),
    );
    _btn2Anim = CurvedAnimation(
      parent: _entranceController,
      curve: const Interval(0.2, 0.7, curve: Curves.easeOut),
    );
    _btn3Anim = CurvedAnimation(
      parent: _entranceController,
      curve: const Interval(0.4, 0.9, curve: Curves.easeOut),
    );

    // Start menu background music
    AudioPlayerService().playMenuBGM();
  }

  @override
  void dispose() {
    _titleController.dispose();
    _bgController.dispose();
    _entranceController.dispose();
    super.dispose();
  }

  // ─────────────────────────── Build ──────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: Stack(
        children: [
          // Floating particles
          _buildParticleLayer(),
          // Main content
          SafeArea(
            child: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 36),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const SizedBox(height: 60),
                    _buildTitle(),
                    const SizedBox(height: 12),
                    _buildSubtitle(),
                    const SizedBox(height: 80),
                    _buildButton(
                      _btn1Anim,
                      'PLAY',
                      Icons.play_arrow_rounded,
                      AppColors.neonCyan,
                      () {
                        AudioPlayerService().stopBGM();
                        AudioPlayerService().playGameStart();
                        context.go('/game');
                      },
                    ),
                    const SizedBox(height: 20),
                    _buildButton(
                      _btn2Anim,
                      'LEADERBOARD',
                      Icons.emoji_events_rounded,
                      AppColors.neonYellow,
                      () {
                        AudioPlayerService().playMenuButton();
                        context.go('/leaderboard');
                      },
                    ),
                    const SizedBox(height: 20),
                    _buildButton(
                    _btn3Anim,
                    'SETTINGS',
                    Icons.settings_rounded,
                    AppColors.neonMagenta,
                    () {
                      // 1. Önce tık sesini çal
                      AudioPlayerService().playMenuButton();
                      // 2. Ayarlar sayfasına git (Projedeki route yapısına göre)
                        context.go('/settings'); 
                      // NOT: Eğer GoRouter kullanmıyorsan üstteki satır yerine şunu yaz: 
                       //Navigator.push(context, MaterialPageRoute(builder: (context) => const SettingsScreen()));
                    },
                  ),
                    const SizedBox(height: 60),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ─────────────────────── Title with glow ────────────────────────────────

  Widget _buildTitle() {
    return AnimatedBuilder(
      animation: _titleGlow,
      builder: (context, _) {
        // 🔴 SİHİRLİ DOKUNUŞ: FittedBox eklendi
        return FittedBox(
          fit: BoxFit.scaleDown, // Sadece sığmadığında yazıyı küçültür
          child: ShaderMask(
            shaderCallback: (bounds) => LinearGradient(
              colors: [
                AppColors.neonCyan,
                AppColors.neonMagenta,
                AppColors.neonCyan,
              ],
            ).createShader(bounds),
            child: Text(
              'TETRISA',
              style: GoogleFonts.orbitron(
                fontSize: 52,
                fontWeight: FontWeight.w900,
                color: Colors.white,
                letterSpacing: 8,
                shadows: [
                  Shadow(
                    color: AppColors.neonCyan.withValues(alpha: _titleGlow.value),
                    blurRadius: 30 * _titleGlow.value,
                  ),
                  Shadow(
                    color: AppColors.neonMagenta.withValues(
                      alpha: _titleGlow.value * 0.6,
                    ),
                    blurRadius: 50 * _titleGlow.value,
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildSubtitle() {
    return Text(
      'NEON EDITION',
      style: GoogleFonts.inter(
        fontSize: 14,
        fontWeight: FontWeight.w500,
        color: AppColors.textSecondary,
        letterSpacing: 6,
      ),
    );
  }

  // ─────────────────── Staggered button helper ───────────────────────────

  Widget _buildButton(
    Animation<double> anim,
    String label,
    IconData icon,
    Color color,
    VoidCallback onTap,
  ) {
    return AnimatedBuilder(
      animation: anim,
      builder: (context, _) {
        return Opacity(
          opacity: anim.value,
          child: Transform.translate(
            offset: Offset(0, 30 * (1 - anim.value)),
            child: NeonButton(
              label: label,
              icon: icon,
              color: color,
              onTap: onTap,
            ),
          ),
        );
      },
    );
  }

  // ─────────────────── Floating particle layer ───────────────────────────

  Widget _buildParticleLayer() {
    return AnimatedBuilder(
      animation: _bgController,
      builder: (context, _) {
        return CustomPaint(
          size: MediaQuery.of(context).size,
          painter: _ParticlePainter(
            particles: _particles,
            progress: _bgController.value,
          ),
        );
      },
    );
  }
}

// ═══════════════════════════════════════════════════════════════════════════
//  Floating particle system (purely decorative)
// ═══════════════════════════════════════════════════════════════════════════

class _Particle {
  _Particle({
    required this.x,
    required this.y,
    required this.radius,
    required this.speed,
    required this.color,
  });

  factory _Particle.random(math.Random rng) {
    const colors = [
      AppColors.neonCyan,
      AppColors.neonMagenta,
      AppColors.neonLime,
      AppColors.neonPurple,
      AppColors.neonYellow,
    ];
    return _Particle(
      x: rng.nextDouble(),
      y: rng.nextDouble(),
      radius: 1.0 + rng.nextDouble() * 2.5,
      speed: 0.3 + rng.nextDouble() * 0.7,
      color: colors[rng.nextInt(colors.length)],
    );
  }

  /// Normalised position [0..1]
  final double x;
  final double y;
  final double radius;

  /// Speed multiplier
  final double speed;
  final Color color;
}

class _ParticlePainter extends CustomPainter {
  _ParticlePainter({required this.particles, required this.progress});

  final List<_Particle> particles;
  final double progress;

  @override
  void paint(Canvas canvas, Size size) {
    for (final p in particles) {
      // Gentle upward drift + slight horizontal sway
      final dy = (p.y - progress * p.speed) % 1.0;
      final dx = p.x + math.sin(progress * math.pi * 2 * p.speed) * 0.02;

      final offset = Offset(dx * size.width, dy * size.height);
      final paint = Paint()
        ..color = p.color.withValues(alpha: 0.35)
        ..maskFilter = MaskFilter.blur(BlurStyle.normal, p.radius * 2);

      canvas.drawCircle(offset, p.radius, paint);
    }
  }

  @override
  bool shouldRepaint(_ParticlePainter old) => old.progress != progress;
}
