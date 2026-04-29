import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';
import '/core/models/score_entry.dart'; // Dosya yolun farklıysa kendine göre düzelt
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../config/theme/app_colors.dart';
import '../../../config/theme/app_theme.dart';
import '../../../features/leaderboard/presentation/widgets/score_card_widget.dart';

/// The leaderboard screen.
///
/// Shows a ranked list of [ScoreCardWidget]s with staggered entrance
/// animations, a weekly-league-reset countdown, and a back button
/// to the main menu.
class LeaderboardScreen extends StatefulWidget {
  const LeaderboardScreen({super.key});

  @override
  State<LeaderboardScreen> createState() => _LeaderboardScreenState();
}

class _LeaderboardScreenState extends State<LeaderboardScreen>
    with SingleTickerProviderStateMixin {

  // Staggered list animation
  late final AnimationController _listController;

  // Weekly reset countdown
  late Timer _countdownTimer;
  Duration _timeUntilReset = Duration.zero;

  @override
  void initState() {
    super.initState();

    _listController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    );

    _computeTimeUntilReset();
    _countdownTimer = Timer.periodic(
      const Duration(seconds: 1),
      (_) => _computeTimeUntilReset(),
    );
  }

  void _computeTimeUntilReset() {
    final now = DateTime.now();
    // Next Monday 00:00:00
    final daysUntilMonday = (DateTime.monday - now.weekday) % 7;
    final nextMonday = DateTime(
      now.year,
      now.month,
      now.day + (daysUntilMonday == 0 ? 7 : daysUntilMonday),
    );
    setState(() {
      _timeUntilReset = nextMonday.difference(now);
    });
  }

  String _getCurrentLeagueWeekId() {
    final now = DateTime.now();
    final int daysSinceMonday = now.weekday - DateTime.monday;
    final DateTime thisMonday = DateTime(now.year, now.month, now.day).subtract(Duration(days: daysSinceMonday));
    return "${thisMonday.year}_${thisMonday.month}_${thisMonday.day}";
  }

  @override
  void dispose() {
    _countdownTimer.cancel();
    _listController.dispose();
    super.dispose();
  }

  // ─────────────────────────── Build ──────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    return Scaffold(
    backgroundColor: AppColors.background,
    body: SafeArea(
      child: Column(
        children: [
          _buildHeader(context),
          _buildResetTimer(),
          const SizedBox(height: 8),
          Expanded(child: _buildScoreList()),
        ],
      ),
    ),
  );
}

  // ─────────────────────── Header ─────────────────────────────────────────

  Widget _buildHeader(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(8, 12, 16, 0),
      child: Row(
        children: [
          IconButton(
            icon: const Icon(Icons.arrow_back_ios_rounded),
            color: AppColors.neonCyan,
            onPressed: () => context.go('/'),
          ),
          const SizedBox(width: 4),
          Text(
            'LEADERBOARD',
            style: GoogleFonts.orbitron(
              fontSize: 22,
              fontWeight: FontWeight.w700,
              color: AppColors.neonCyan,
              letterSpacing: 2,
            ),
          ),
          const Spacer(),
          Icon(
            Icons.emoji_events_rounded,
            color: AppColors.neonYellow.withValues(alpha: 0.8),
            size: 28,
          ),
        ],
      ),
    );
  }

  // ─────────────────── Weekly Reset Timer ─────────────────────────────────

  Widget _buildResetTimer() {
    final d = _timeUntilReset;
    final days = d.inDays;
    final hours = d.inHours % 24;
    final minutes = d.inMinutes % 60;
    final seconds = d.inSeconds % 60;

    return Container(
      margin: const EdgeInsets.fromLTRB(20, 16, 20, 0),
      padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 20),
      decoration: BoxDecoration(
        color: AppColors.surfaceVariant.withValues(alpha: 0.5),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: AppColors.neonPurple.withValues(alpha: 0.3),
        ),
        boxShadow: AppTheme.neonGlowSubtle(AppColors.neonPurple),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.timer_outlined,
              color: AppColors.neonPurple.withValues(alpha: 0.8), size: 20),
          const SizedBox(width: 10),
          Text(
            'LEAGUE RESETS IN',
            style: GoogleFonts.inter(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: AppColors.textSecondary,
              letterSpacing: 1.5,
            ),
          ),
          const SizedBox(width: 12),
          _timerSegment('$days', 'D'),
          _timerDivider(),
          _timerSegment(hours.toString().padLeft(2, '0'), 'H'),
          _timerDivider(),
          _timerSegment(minutes.toString().padLeft(2, '0'), 'M'),
          _timerDivider(),
          _timerSegment(seconds.toString().padLeft(2, '0'), 'S'),
        ],
      ),
    );
  }

  Widget _timerSegment(String value, String label) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          value,
          style: GoogleFonts.orbitron(
            fontSize: 16,
            fontWeight: FontWeight.w700,
            color: AppColors.neonPurple,
          ),
        ),
        Text(
          label,
          style: GoogleFonts.inter(
            fontSize: 9,
            color: AppColors.textSecondary,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }

  Widget _timerDivider() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 6),
      child: Text(
        ':',
        style: GoogleFonts.orbitron(
          fontSize: 14,
          fontWeight: FontWeight.w700,
          color: AppColors.neonPurple.withValues(alpha: 0.5),
        ),
      ),
    );
  }

  // ─────────────────── Score List ──────────────────────────────────────────

  // ─────────────────── Score List (Firebase Integrated) ────────────────────

  Widget _buildScoreList() {
    return StreamBuilder<QuerySnapshot>(
      // Firebase'den BU HAFTANIN skorlarını çekiyoruz
      stream: FirebaseFirestore.instance
          .collection('leaderboard_${_getCurrentLeagueWeekId()}') // 🔴 BURASI DEĞİŞTİ
          .orderBy('score', descending: true)
          .limit(10)
          .snapshots(),
      builder: (context, snapshot) {
        // Yükleniyor durumu
        if (!snapshot.hasData) {
          return const SizedBox.shrink(); 
        }

        // Hata durumu
        if (snapshot.hasError) {
          return Center(
            child: Text(
              'Error loading scores!',
              style: GoogleFonts.inter(color: AppColors.error),
            ),
          );
        }

        // Boş liste durumu
        if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
          return _buildEmptyState();
        }

        final docs = snapshot.data!.docs;

        // 2. Veri geldiğinde o harika giriş animasyonunu tetikliyoruz
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (_listController.status == AnimationStatus.dismissed) {
            _listController.forward();
          }
        });

        // 3. Senin kendi animasyonlu liste tasarımın
        return AnimatedBuilder(
          animation: _listController,
          builder: (context, _) {
            return ListView.builder(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
              itemCount: docs.length,
              itemBuilder: (context, index) {
                // Firebase'den gelen ham veriyi alıyoruz
                final data = docs[index].data() as Map<String, dynamic>;

                // Kendi ScoreEntry modeline dönüştürüyoruz
                final entry = ScoreEntry(
                  playerName: data['playerName'] ?? 'Player',
                  score: data['score'] ?? 0,
                  date: (data['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
                );

                // Kademeli animasyon hesaplamaları (Senin orijinal kodun)
                final start = (index / docs.length) * 0.6;
                final end = start + 0.4;
                final anim = CurvedAnimation(
                  parent: _listController,
                  curve: Interval(
                    start.clamp(0.0, 1.0),
                    end.clamp(0.0, 1.0),
                    curve: Curves.easeOutCubic,
                  ),
                );

                return Opacity(
                  opacity: anim.value,
                  child: Transform.translate(
                    offset: Offset(0, 30 * (1 - anim.value)),
                    child: ScoreCardWidget(
                      entry: entry,
                      rank: index + 1, // 1., 2., 3. sıra
                    ),
                  ),
                );
              },
            );
          },
        );
      },
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.emoji_events_outlined,
            size: 64,
            color: AppColors.textSecondary.withValues(alpha: 0.4),
          ),
          const SizedBox(height: 16),
          Text(
            'No scores yet',
            style: GoogleFonts.orbitron(
              fontSize: 18,
              fontWeight: FontWeight.w600,
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Play a game to get started!',
            style: GoogleFonts.inter(
              fontSize: 14,
              color: AppColors.textSecondary.withValues(alpha: 0.7),
            ),
          ),
        ],
      ),
    );
  }
}
