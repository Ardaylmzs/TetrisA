import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';

import '/config/theme/app_colors.dart';
import '/config/theme/app_theme.dart';
import '/core/models/score_entry.dart';

/// A neon-bordered card displaying a single leaderboard entry.
///
/// The top-3 ranks receive special medal-accent colours:
///  1. 🥇 Gold
///  2. 🥈 Silver
///  3. 🥉 Bronze
class ScoreCardWidget extends StatelessWidget {
  const ScoreCardWidget({
    super.key,
    required this.entry,
    required this.rank,
  });

  final ScoreEntry entry;

  /// 1-based rank.
  final int rank;

  // ── Medal palette ──────────────────────────────────────────────────────
  static const _gold = Color(0xFFFFD700);
  static const _silver = Color(0xFFC0C0C0);
  static const _bronze = Color(0xFFCD7F32);

  Color get _accentColor {
    switch (rank) {
      case 1:
        return _gold;
      case 2:
        return _silver;
      case 3:
        return _bronze;
      default:
        return AppColors.neonCyan;
    }
  }

  String get _medalEmoji {
    switch (rank) {
      case 1:
        return '🥇';
      case 2:
        return '🥈';
      case 3:
        return '🥉';
      default:
        return '#$rank';
    }
  }

  @override
  Widget build(BuildContext context) {
    final isTopThree = rank <= 3;
    final dateStr = DateFormat('dd MMM yyyy').format(entry.date);

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: _accentColor.withValues(alpha: isTopThree ? 0.7 : 0.25),
          width: isTopThree ? 1.5 : 1,
        ),
        boxShadow: isTopThree
            ? AppTheme.neonGlowSubtle(_accentColor)
            : [],
      ),
      child: Row(
        children: [
          // ── Rank badge ──────────────────────────────────────────────────
          Container(
            width: 44,
            height: 44,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: _accentColor.withValues(alpha: 0.12),
              shape: BoxShape.circle,
              border: Border.all(
                color: _accentColor.withValues(alpha: 0.5),
              ),
            ),
            child: isTopThree
                ? Text(
                    _medalEmoji,
                    style: const TextStyle(fontSize: 20),
                  )
                : Text(
                    '$rank',
                    style: GoogleFonts.orbitron(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: _accentColor,
                    ),
                  ),
          ),
          const SizedBox(width: 14),
          // ── Name & date ─────────────────────────────────────────────────
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  entry.playerName,
                  style: GoogleFonts.inter(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 2),
                Text(
                  dateStr,
                  style: GoogleFonts.inter(
                    fontSize: 11,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          // ── Score ───────────────────────────────────────────────────────
          Text(
            '${entry.score}',
            style: GoogleFonts.orbitron(
              fontSize: 18,
              fontWeight: FontWeight.w700,
              color: _accentColor,
            ),
          ),
        ],
      ),
    );
  }
}
