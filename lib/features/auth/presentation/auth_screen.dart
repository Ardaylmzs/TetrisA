import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:go_router/go_router.dart'; // YENİ: Yönlendirme için eklendi

// YENİ: Kendi yazdığımız Auth Servisini import ediyoruz.
// Kendi dosya yoluna göre burayı düzeltmeyi unutma!
import '../../../core/services/auth_service.dart';

// ═══════════════════════════════════════════════════════════════════════════════
//  AuthScreen — Cyber-neon Login / Register screen for the Tetris app.
// ═══════════════════════════════════════════════════════════════════════════════

/// Colour constants scoped to this screen.
class _C {
  _C._();
  static const Color bg = Color(0xFF0B0C10);
  static const Color surface = Color(0xFF12131A);
  static const Color cyan = Color(0xFF00FFFF);
  static const Color magenta = Color(0xFFFF00FF);
  static const Color white = Color(0xFFF0F0FF);
  static const Color hint = Color(0xFF6B6B8D);
  static const Color fieldFill = Color(0x1AFFFFFF); // ~10 %
  static const Color fieldBorder = Color(0x33FFFFFF); // ~20 %
}

class AuthScreen extends StatefulWidget {
  const AuthScreen({super.key});

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen>
    with TickerProviderStateMixin {
  // ───────────────────────── State ─────────────────────────────────────────
  bool _isLogin = true;
  bool _isSubmitting = false;
  bool _obscurePassword = true;

  // ───────────────────────── Controllers ───────────────────────────────────
  final _formKey = GlobalKey<FormState>();
  final _usernameCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _passwordCtrl = TextEditingController();

  // ───────────────────────── Animations ────────────────────────────────────
  late final AnimationController _glowCtrl;
  late final Animation<double> _glow;

  late final AnimationController _particleCtrl;
  late final List<_Particle> _particles;

  @override
  void initState() {
    super.initState();

    // Title / button glow pulse
    _glowCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2200),
    )..repeat(reverse: true);
    _glow = Tween<double>(begin: 0.35, end: 1.0).animate(
      CurvedAnimation(parent: _glowCtrl, curve: Curves.easeInOut),
    );

    // Background particle drift
    _particleCtrl = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 30),
    )..repeat();
    final rng = math.Random(77);
    _particles = List.generate(25, (_) => _Particle.random(rng));
  }

  @override
  void dispose() {
    _usernameCtrl.dispose();
    _emailCtrl.dispose();
    _passwordCtrl.dispose();
    _glowCtrl.dispose();
    _particleCtrl.dispose();
    super.dispose();
  }

  // ───────────────────────── Auth Stub (MOTOR BAĞLANDI 🚀) ─────────────────

  Future<void> _submit() async {
    // Formdaki hataları kontrol et
    if (!(_formKey.currentState?.validate() ?? false)) return;

    setState(() => _isSubmitting = true);

    final email = _emailCtrl.text.trim();
    final password = _passwordCtrl.text.trim();
    final username = _usernameCtrl.text.trim();

    try {
      String? errorMessage;

      if (_isLogin) {
        // 1. GİRİŞ YAP (LOGIN) MOTORU
        errorMessage = await AuthService().signIn(email, password);
      } else {
        // 2. KAYIT OL (REGISTER) MOTORU
        errorMessage = await AuthService().signUp(email, password, username);
      }

      if (!mounted) return; // Context hayatta mı kontrolü

      // Eğer errorMessage doluysa bir hata çıkmıştır (Örn: Şifre yanlış)
      if (errorMessage != null) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              errorMessage,
              style: GoogleFonts.inter(fontWeight: FontWeight.w600),
            ),
            backgroundColor: _C.magenta.withValues(alpha: 0.85),
          ),
        );
      } else {
        // Hata yoksa BAŞARILI! Ayarlar veya Ana menüye geri dön
        context.pop(); 
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Bilinmeyen bir hata oluştu: $e'),
            backgroundColor: _C.magenta.withValues(alpha: 0.85),
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  void _toggleMode() {
    setState(() {
      _isLogin = !_isLogin;
      _formKey.currentState?.reset();
      _usernameCtrl.clear();
      _emailCtrl.clear();
      _passwordCtrl.clear();
      _obscurePassword = true;
    });
  }

  // ═══════════════════════════════════════════════════════════════════════════
  //  Build
  // ═══════════════════════════════════════════════════════════════════════════

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _C.bg,
      body: Stack(
        children: [
          // Floating particles
          _buildParticles(),
          
          // Geri Tuşu (Ekranın sol üst köşesine ekledik)
          Positioned(
            top: 48,
            left: 16,
            child: IconButton(
              icon: const Icon(Icons.arrow_back_ios_new_rounded),
              color: _C.cyan,
              onPressed: () => context.pop(),
            ),
          ),

          // Foreground content
          SafeArea(
            child: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 32),
                child: AnimatedBuilder(
                  animation: _glow,
                  builder: (context, _) => _buildContent(),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildContent() {
    return Form(
      key: _formKey,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const SizedBox(height: 24),
          _buildLogo(),
          const SizedBox(height: 8),
          _buildTitle(),
          const SizedBox(height: 6),
          _buildSubtitle(),
          const SizedBox(height: 44),

          // ── Fields ──────────────────────────────────────────────────────
          AnimatedSize(
            duration: const Duration(milliseconds: 350),
            curve: Curves.easeInOut,
            child: _isLogin
                ? const SizedBox.shrink()
                : Padding(
                    padding: const EdgeInsets.only(bottom: 16),
                    child: _buildTextField(
                      controller: _usernameCtrl,
                      hint: 'Username',
                      icon: Icons.person_outline_rounded,
                      validator: (v) => (v == null || v.trim().length < 3)
                          ? 'Min 3 characters'
                          : null,
                    ),
                  ),
          ),

          _buildTextField(
            controller: _emailCtrl,
            hint: 'Email',
            icon: Icons.email_outlined,
            keyboardType: TextInputType.emailAddress,
            validator: (v) {
              if (v == null || v.trim().isEmpty) return 'Required';
              if (!v.contains('@')) return 'Invalid email';
              return null;
            },
          ),
          const SizedBox(height: 16),

          _buildTextField(
            controller: _passwordCtrl,
            hint: 'Password',
            icon: Icons.lock_outline_rounded,
            obscure: _obscurePassword,
            suffixIcon: IconButton(
              icon: Icon(
                _obscurePassword
                    ? Icons.visibility_off_rounded
                    : Icons.visibility_rounded,
                color: _C.hint,
                size: 20,
              ),
              onPressed: () =>
                  setState(() => _obscurePassword = !_obscurePassword),
            ),
            validator: (v) => (v == null || v.length < 6)
                ? 'Min 6 characters'
                : null,
          ),
          const SizedBox(height: 36),

          // ── Main action button ──────────────────────────────────────────
          _buildNeonButton(),
          const SizedBox(height: 24),

          // ── Mode toggle ─────────────────────────────────────────────────
          _buildModeToggle(),
          const SizedBox(height: 32),
        ],
      ),
    );
  }

  // ═══════════════════════════════════════════════════════════════════════════
  //  Header widgets
  // ═══════════════════════════════════════════════════════════════════════════

  Widget _buildLogo() {
    return Container(
      width: 72,
      height: 72,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            _C.cyan.withValues(alpha: 0.15),
            _C.magenta.withValues(alpha: 0.10),
          ],
        ),
        border: Border.all(
          color: _C.cyan.withValues(alpha: 0.5 * _glow.value),
          width: 1.5,
        ),
        boxShadow: [
          BoxShadow(
            color: _C.cyan.withValues(alpha: 0.25 * _glow.value),
            blurRadius: 24 * _glow.value,
          ),
        ],
      ),
      child: Icon(
        Icons.grid_view_rounded,
        color: _C.cyan,
        size: 32,
      ),
    );
  }

  Widget _buildTitle() {
    return FittedBox(
      fit: BoxFit.scaleDown, // Sadece sığmadığı zaman küçültür, sığıyorsa bozmaz
      child: ShaderMask(
        shaderCallback: (bounds) => const LinearGradient(
          colors: [_C.cyan, _C.magenta, _C.cyan],
        ).createShader(bounds),
        child: Text(
          'TETRISA', // Kendi koyduğun isim
          style: GoogleFonts.orbitron(
            fontSize: 38, // Orijinal boyutumuzu koruyoruz
            fontWeight: FontWeight.w900,
            color: Colors.white,
            letterSpacing: 10, // Bu geniş boşluklar telefonda sorun yaratıyordu
            shadows: [
              Shadow(
                color: _C.cyan.withValues(alpha: _glow.value * 0.7),
                blurRadius: 20 * _glow.value,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSubtitle() {
    return Text(
      _isLogin ? 'WELCOME BACK, PLAYER' : 'CREATE YOUR ACCOUNT',
      style: GoogleFonts.orbitron(
        fontSize: 10,
        fontWeight: FontWeight.w500,
        color: _C.hint,
        letterSpacing: 4,
      ),
    );
  }

  // ═══════════════════════════════════════════════════════════════════════════
  //  Reusable neon TextField
  // ═══════════════════════════════════════════════════════════════════════════

  Widget _buildTextField({
    required TextEditingController controller,
    required String hint,
    required IconData icon,
    TextInputType keyboardType = TextInputType.text,
    bool obscure = false,
    Widget? suffixIcon,
    String? Function(String?)? validator,
  }) {
    return TextFormField(
      controller: controller,
      obscureText: obscure,
      keyboardType: keyboardType,
      validator: validator,
      style: GoogleFonts.inter(
        fontSize: 15,
        color: _C.white,
      ),
      cursorColor: _C.cyan,
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: GoogleFonts.inter(
          fontSize: 14,
          color: _C.hint,
        ),
        prefixIcon: Icon(icon, color: _C.hint, size: 20),
        suffixIcon: suffixIcon,
        filled: true,
        fillColor: _C.fieldFill,
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        // Borders
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: _C.fieldBorder, width: 1),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: _C.cyan, width: 1.5),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(
            color: _C.magenta.withValues(alpha: 0.7),
            width: 1,
          ),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: _C.magenta, width: 1.5),
        ),
        errorStyle: GoogleFonts.inter(
          color: _C.magenta,
          fontSize: 11,
        ),
      ),
    );
  }

  // ═══════════════════════════════════════════════════════════════════════════
  //  Neon action button
  // ═══════════════════════════════════════════════════════════════════════════

  Widget _buildNeonButton() {
    return GestureDetector(
      onTap: _isSubmitting ? null : _submit,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        width: double.infinity,
        height: 56,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          gradient: LinearGradient(
            colors: [
              _C.cyan.withValues(alpha: 0.15),
              _C.magenta.withValues(alpha: 0.08),
            ],
          ),
          border: Border.all(
            color: _C.cyan.withValues(alpha: 0.8),
            width: 1.5,
          ),
          boxShadow: [
            // Inner tight glow
            BoxShadow(
              color: _C.cyan.withValues(alpha: 0.3 * _glow.value),
              blurRadius: 10 * _glow.value,
              spreadRadius: 0,
            ),
            // Outer soft glow
            BoxShadow(
              color: _C.cyan.withValues(alpha: 0.15 * _glow.value),
              blurRadius: 28 * _glow.value,
              spreadRadius: 1,
            ),
          ],
        ),
        child: Center(
          child: _isSubmitting
              ? const SizedBox(
                  width: 22,
                  height: 22,
                  child: CircularProgressIndicator(
                    strokeWidth: 2.5,
                    color: _C.cyan,
                  ),
                )
              : Text(
                  _isLogin ? 'ENTER' : 'INITIALIZE',
                  style: GoogleFonts.orbitron(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: _C.cyan,
                    letterSpacing: 6,
                  ),
                ),
        ),
      ),
    );
  }

  // ═══════════════════════════════════════════════════════════════════════════
  //  Mode toggle
  // ═══════════════════════════════════════════════════════════════════════════

  Widget _buildModeToggle() {
    return TextButton(
      onPressed: _toggleMode,
      child: RichText(
        text: TextSpan(
          style: GoogleFonts.inter(fontSize: 13, color: _C.hint),
          children: [
            TextSpan(
              text: _isLogin
                  ? "Don't have an account?  "
                  : 'Already have an account?  ',
            ),
            TextSpan(
              text: _isLogin ? 'Register' : 'Login',
              style: GoogleFonts.orbitron(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: _C.cyan,
                letterSpacing: 1.5,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ═══════════════════════════════════════════════════════════════════════════
  //  Floating particle layer
  // ═══════════════════════════════════════════════════════════════════════════

  Widget _buildParticles() {
    return AnimatedBuilder(
      animation: _particleCtrl,
      builder: (context, _) {
        return CustomPaint(
          size: MediaQuery.of(context).size,
          painter: _ParticlePainter(
            particles: _particles,
            progress: _particleCtrl.value,
          ),
        );
      },
    );
  }
}

// ═══════════════════════════════════════════════════════════════════════════════
//  Decorative particle system (same style as the menu screen)
// ═══════════════════════════════════════════════════════════════════════════════

class _Particle {
  _Particle({
    required this.x,
    required this.y,
    required this.radius,
    required this.speed,
    required this.color,
  });

  factory _Particle.random(math.Random rng) {
    const colors = [_C.cyan, _C.magenta];
    return _Particle(
      x: rng.nextDouble(),
      y: rng.nextDouble(),
      radius: 0.8 + rng.nextDouble() * 2.0,
      speed: 0.2 + rng.nextDouble() * 0.6,
      color: colors[rng.nextInt(colors.length)],
    );
  }

  final double x, y, radius, speed;
  final Color color;
}

class _ParticlePainter extends CustomPainter {
  _ParticlePainter({required this.particles, required this.progress});

  final List<_Particle> particles;
  final double progress;

  @override
  void paint(Canvas canvas, Size size) {
    for (final p in particles) {
      final dy = (p.y - progress * p.speed) % 1.0;
      final dx = p.x + math.sin(progress * math.pi * 2 * p.speed) * 0.015;
      final offset = Offset(dx * size.width, dy * size.height);
      final paint = Paint()
        ..color = p.color.withValues(alpha: 0.25)
        ..maskFilter = MaskFilter.blur(BlurStyle.normal, p.radius * 2.5);
      canvas.drawCircle(offset, p.radius, paint);
    }
  }

  @override
  bool shouldRepaint(_ParticlePainter old) => old.progress != progress;
}