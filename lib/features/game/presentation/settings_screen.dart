import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:firebase_auth/firebase_auth.dart'; // 🔴 YENİ: Firebase Kimlik Doğrulama eklendi!

import '../../../config/theme/app_colors.dart';
import '../../../config/theme/app_theme.dart';
import '../../../core/services/audio_player_service.dart';

// Sadece ses ayarları için SharedPreferences anahtarları kaldı
const String _kIsBgmOn = 'isBgmOn';
const String _kIsSfxOn = 'isSfxOn';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen>
    with SingleTickerProviderStateMixin {
  
  late final AnimationController _glowController;
  late final Animation<double> _glowAnim;

  // Persisted values (Sadece Ses Ayarları)
  bool _isBgmOn = true;
  bool _isSfxOn = true;

  bool _isLoading = true;

  @override
  void initState() {
    super.initState();

    _glowController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2400),
    )..repeat(reverse: true);

    _glowAnim = Tween<double>(begin: 0.4, end: 1.0).animate(
      CurvedAnimation(parent: _glowController, curve: Curves.easeInOut),
    );

    _loadPreferences();
  }

  Future<void> _loadPreferences() async {
    final prefs = await SharedPreferences.getInstance();

    final savedBgm = prefs.getBool(_kIsBgmOn);
    final savedSfx = prefs.getBool(_kIsSfxOn);

    if (!mounted) return;

    setState(() {
      _isBgmOn = savedBgm ?? true;
      _isSfxOn = savedSfx ?? true;
      _isLoading = false;
    });

    final audio = AudioPlayerService();
    await audio.setBgmMuted(!_isBgmOn);
    audio.setSfxMuted(!_isSfxOn);
  }

  @override
  void dispose() {
    _glowController.dispose();
    super.dispose();
  }

  Future<void> _toggleBgm(bool isOn) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('isBgmOn', isOn); // _kIsBgmOn değişkeni kullanıyorsan onu yaz
    
    setState(() => _isBgmOn = isOn);
    
    // Arka plan müziğine kesin emir veriyoruz (Ekranda AÇIK ise Sessizlik KAPALI olmalı)
    await AudioPlayerService().setBgmMuted(!isOn);
  }

  Future<void> _toggleSfx(bool isOn) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('isSfxOn', isOn); // _kIsSfxOn değişkeni kullanıyorsan onu yaz
    
    setState(() => _isSfxOn = isOn);
    
    // Efekt seslerine kesin emir veriyoruz
    AudioPlayerService().setSfxMuted(!isOn);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded),
          color: AppColors.neonCyan,
          onPressed: () => context.go('/'),
        ),
        title: Text(
          'SETTINGS',
          style: GoogleFonts.orbitron(
            fontSize: 20,
            fontWeight: FontWeight.w700,
            color: AppColors.neonCyan,
            letterSpacing: 3,
          ),
        ),
        centerTitle: true,
        elevation: 0,
      ),
      body: _isLoading
          ? const Center(
              child: CircularProgressIndicator(color: AppColors.neonCyan),
            )
          : AnimatedBuilder(
              animation: _glowAnim,
              builder: (context, _) => _buildBody(),
            ),
    );
  }

  Widget _buildBody() {
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 8),
          
          // ── Section header: Profile ──────────────────────────────────
          _buildSectionHeader('PROFILE', Icons.person_outline_rounded),
          const SizedBox(height: 16),
          
          // 🔴 YENİ: Firebase Anlık Kullanıcı Dinleyicisi
          StreamBuilder<User?>(
            stream: FirebaseAuth.instance.authStateChanges(),
            builder: (context, snapshot) {
              final user = snapshot.data;
              
              // Eğer giriş yapmış bir kullanıcı varsa bilgileri göster
              if (user != null) {
                return _buildLoggedInTile(user);
              }
              
              // Eğer kimse giriş yapmamışsa LOGIN butonunu göster
              return _buildLoggedOutTile(context);
            },
          ),
          
          const SizedBox(height: 32),
          
          // ── Section header: Audio ───────────────────────────────────
          _buildSectionHeader('AUDIO', Icons.headphones_rounded),
          const SizedBox(height: 16),
          _buildToggleTile(
            title: 'Background Music',
            subtitle: _isBgmOn ? 'Playing' : 'Muted',
            icon: _isBgmOn ? Icons.music_note_rounded : Icons.music_off_rounded,
            color: AppColors.neonMagenta,
            value: _isBgmOn,
            onChanged: _toggleBgm,
          ),
          const SizedBox(height: 12),
          _buildToggleTile(
            title: 'Sound Effects',
            subtitle: _isSfxOn ? 'On' : 'Off',
            icon: _isSfxOn ? Icons.volume_up_rounded : Icons.volume_off_rounded,
            color: AppColors.neonLime,
            value: _isSfxOn,
            onChanged: _toggleSfx,
          ),
          const SizedBox(height: 48),
          
          // ── App version footer ──────────────────────────────────────
          Center(
            child: Text(
              'TETRISA NEON EDITION  v1.1.0',
              style: GoogleFonts.inter(
                fontSize: 11,
                color: AppColors.textSecondary.withValues(alpha: 0.5),
                letterSpacing: 2,
              ),
            ),
          ),
          const SizedBox(height: 24),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(String title, IconData icon) {
    return Row(
      children: [
        Icon(icon, color: AppColors.neonCyan, size: 18),
        const SizedBox(width: 8),
        Text(
          title,
          style: GoogleFonts.orbitron(
            fontSize: 13,
            fontWeight: FontWeight.w700,
            color: AppColors.neonCyan,
            letterSpacing: 4,
          ),
        ),
      ],
    );
  }

  // ──────────────────── GİRİŞ YAPILMIŞ DURUM KUTUCUĞU ─────────────────────
  Widget _buildLoggedInTile(User user) {
    // Kullanıcının ismini al, yoksa 'Player' yaz
    final String displayName = user.displayName ?? 'Player';
    final String firstLetter = displayName.isNotEmpty ? displayName[0].toUpperCase() : 'P';

    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: AppColors.neonCyan.withValues(alpha: 0.3),
        ),
        boxShadow: AppTheme.neonGlowSubtle(AppColors.neonCyan),
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
        leading: Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: AppColors.neonCyan.withValues(alpha: 0.1),
            border: Border.all(color: AppColors.neonCyan.withValues(alpha: 0.4)),
          ),
          child: Center(
            child: Text(
              firstLetter,
              style: GoogleFonts.orbitron(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: AppColors.neonCyan,
              ),
            ),
          ),
        ),
        title: Text(
          'Cloud Account Active',
          style: GoogleFonts.inter(
            fontSize: 11,
            color: AppColors.textSecondary,
            letterSpacing: 1,
          ),
        ),
        subtitle: Text(
          displayName.toUpperCase(),
          style: GoogleFonts.orbitron(
            fontSize: 16,
            fontWeight: FontWeight.w700,
            color: AppColors.textPrimary,
            letterSpacing: 1,
          ),
        ),
        trailing: IconButton(
          icon: Icon(
            Icons.logout_rounded,
            color: AppColors.neonMagenta.withValues(alpha: 0.8),
            size: 22,
          ),
          onPressed: () async {
            // Çıkış yapma işlemi
            await FirebaseAuth.instance.signOut();
          },
          tooltip: 'Logout',
        ),
      ),
    );
  }

  // ──────────────────── GİRİŞ YAPILMAMIŞ (LOGIN) DURUM KUTUCUĞU ───────────
  Widget _buildLoggedOutTile(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: AppColors.neonMagenta.withValues(alpha: 0.3),
        ),
        boxShadow: AppTheme.neonGlowSubtle(AppColors.neonMagenta),
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
        leading: Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: AppColors.neonMagenta.withValues(alpha: 0.1),
            border: Border.all(
              color: AppColors.neonMagenta.withValues(alpha: 0.4),
            ),
          ),
          child: const Center(
            child: Icon(
              Icons.cloud_off_rounded,
              color: AppColors.neonMagenta,
              size: 20,
            ),
          ),
        ),
        title: Text(
          'No Account Connected',
          style: GoogleFonts.inter(
            fontSize: 11,
            color: AppColors.textSecondary,
            letterSpacing: 1,
          ),
        ),
        subtitle: Text(
          'LOGIN / REGISTER',
          style: GoogleFonts.orbitron(
            fontSize: 14,
            fontWeight: FontWeight.w700,
            color: AppColors.neonMagenta,
            letterSpacing: 1,
          ),
        ),
        trailing: Icon(
          Icons.arrow_forward_ios_rounded,
          color: AppColors.neonMagenta.withValues(alpha: 0.6),
          size: 18,
        ),
        onTap: () {
          context.push('/auth');
        },
      ),
    );
  }

  Widget _buildToggleTile({
    required String title,
    required String subtitle,
    required IconData icon,
    required Color color,
    required bool value,
    required ValueChanged<bool> onChanged,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: color.withValues(alpha: value ? 0.3 : 0.1),
        ),
        boxShadow: value ? AppTheme.neonGlowSubtle(color) : null,
      ),
      child: SwitchListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 4),
        secondary: AnimatedContainer(
          duration: const Duration(milliseconds: 300),
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: color.withValues(alpha: value ? 0.15 : 0.05),
            border: Border.all(
              color: color.withValues(alpha: value ? 0.5 : 0.15),
            ),
            boxShadow: value
                ? [
                    BoxShadow(
                      color: color.withValues(alpha: 0.3 * _glowAnim.value),
                      blurRadius: 12 * _glowAnim.value,
                    ),
                  ]
                : null,
          ),
          child: Icon(icon, color: color, size: 20),
        ),
        title: Text(
          title,
          style: GoogleFonts.orbitron(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: AppColors.textPrimary,
            letterSpacing: 1,
          ),
        ),
        subtitle: Text(
          subtitle,
          style: GoogleFonts.inter(
            fontSize: 12,
            color: value ? color : AppColors.textSecondary,
          ),
        ),
        value: value,
        onChanged: onChanged,
        activeColor: color,
        activeTrackColor: color.withValues(alpha: 0.3),
        inactiveThumbColor: AppColors.textSecondary,
        inactiveTrackColor: AppColors.surfaceVariant,
      ),
    );
  }
}