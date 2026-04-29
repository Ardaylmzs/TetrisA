import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'app_colors.dart';

/// Central theme configuration for the Tetris app.
///
/// Uses Material 3 dark scheme with neon accents, Google Fonts
/// (Orbitron for display/headings, Inter for body), and a helper
/// for adding neon-glow [BoxShadow] effects.
class AppTheme {
  AppTheme._();

  // ─────────────────────── Public Theme Data ──────────────────────────────

  static ThemeData get darkTheme {
    final colorScheme = ColorScheme.dark(
      brightness: Brightness.dark,
      primary: AppColors.neonCyan,
      onPrimary: AppColors.background,
      primaryContainer: AppColors.neonCyan.withValues(alpha: 0.15),
      onPrimaryContainer: AppColors.neonCyan,
      secondary: AppColors.neonMagenta,
      onSecondary: AppColors.background,
      secondaryContainer: AppColors.neonMagenta.withValues(alpha: 0.15),
      onSecondaryContainer: AppColors.neonMagenta,
      tertiary: AppColors.neonLime,
      onTertiary: AppColors.background,
      tertiaryContainer: AppColors.neonLime.withValues(alpha: 0.15),
      onTertiaryContainer: AppColors.neonLime,
      error: AppColors.error,
      onError: AppColors.textPrimary,
      surface: AppColors.surface,
      onSurface: AppColors.textPrimary,
      surfaceContainerHighest: AppColors.surfaceVariant,
      onSurfaceVariant: AppColors.textSecondary,
      outline: AppColors.gridLine,
      shadow: Colors.black,
    );

    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: AppColors.background,
      // ── Typography ──────────────────────────────────────────────────────
      textTheme: _buildTextTheme(),
      // ── AppBar ──────────────────────────────────────────────────────────
      appBarTheme: AppBarTheme(
        backgroundColor: AppColors.background,
        foregroundColor: AppColors.textPrimary,
        elevation: 0,
        centerTitle: true,
        titleTextStyle: GoogleFonts.orbitron(
          fontSize: 20,
          fontWeight: FontWeight.w700,
          color: AppColors.neonCyan,
          letterSpacing: 2,
        ),
      ),
      // ── Elevated Button ─────────────────────────────────────────────────
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.neonCyan,
          foregroundColor: AppColors.background,
          textStyle: GoogleFonts.orbitron(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            letterSpacing: 1.5,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 14),
          elevation: 0,
        ),
      ),
      // ── Outlined Button ─────────────────────────────────────────────────
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: AppColors.neonCyan,
          side: const BorderSide(color: AppColors.neonCyan, width: 1.5),
          textStyle: GoogleFonts.orbitron(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            letterSpacing: 1.5,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 14),
        ),
      ),
      // ── Icon Button ─────────────────────────────────────────────────────
      iconButtonTheme: IconButtonThemeData(
        style: IconButton.styleFrom(
          foregroundColor: AppColors.neonCyan,
        ),
      ),
      // ── Card ────────────────────────────────────────────────────────────
      cardTheme: CardThemeData(
        color: AppColors.surface,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(
            color: AppColors.neonCyan.withValues(alpha: 0.15),
          ),
        ),
      ),
      // ── Dialog ──────────────────────────────────────────────────────────
      dialogTheme: DialogThemeData(
        backgroundColor: AppColors.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: BorderSide(
            color: AppColors.neonCyan.withValues(alpha: 0.25),
          ),
        ),
        titleTextStyle: GoogleFonts.orbitron(
          fontSize: 22,
          fontWeight: FontWeight.w700,
          color: AppColors.neonCyan,
        ),
      ),
      // ── Snack Bar ───────────────────────────────────────────────────────
      snackBarTheme: SnackBarThemeData(
        backgroundColor: AppColors.surfaceVariant,
        contentTextStyle: GoogleFonts.inter(
          color: AppColors.textPrimary,
          fontSize: 14,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  // ─────────────────────── Text Theme ─────────────────────────────────────

  static TextTheme _buildTextTheme() {
    // Orbitron for display & headline styles
    final orbitron = GoogleFonts.orbitronTextTheme(
      const TextTheme(
        displayLarge: TextStyle(fontSize: 57, fontWeight: FontWeight.w700),
        displayMedium: TextStyle(fontSize: 45, fontWeight: FontWeight.w700),
        displaySmall: TextStyle(fontSize: 36, fontWeight: FontWeight.w600),
        headlineLarge: TextStyle(fontSize: 32, fontWeight: FontWeight.w600),
        headlineMedium: TextStyle(fontSize: 28, fontWeight: FontWeight.w600),
        headlineSmall: TextStyle(fontSize: 24, fontWeight: FontWeight.w600),
        titleLarge: TextStyle(fontSize: 22, fontWeight: FontWeight.w600),
        titleMedium: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
        titleSmall: TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
      ),
    );

    // Inter for body & label styles
    final inter = GoogleFonts.interTextTheme(
      const TextTheme(
        bodyLarge: TextStyle(fontSize: 16, fontWeight: FontWeight.w400),
        bodyMedium: TextStyle(fontSize: 14, fontWeight: FontWeight.w400),
        bodySmall: TextStyle(fontSize: 12, fontWeight: FontWeight.w400),
        labelLarge: TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
        labelMedium: TextStyle(fontSize: 12, fontWeight: FontWeight.w500),
        labelSmall: TextStyle(fontSize: 11, fontWeight: FontWeight.w500),
      ),
    );

    // Merge: Orbitron headings + Inter body, all in light text
    return orbitron.merge(inter).apply(
          bodyColor: AppColors.textPrimary,
          displayColor: AppColors.textPrimary,
        );
  }

  // ─────────────────── Neon Glow Box Shadows ──────────────────────────────

  /// Creates a list of [BoxShadow]s that produce a neon-glow effect
  /// around a widget.
  ///
  /// ```dart
  /// Container(
  ///   decoration: BoxDecoration(
  ///     boxShadow: AppTheme.neonGlow(AppColors.neonCyan),
  ///   ),
  /// )
  /// ```
  static List<BoxShadow> neonGlow(
    Color color, {
    double intensity = 1.0,
    double blurRadius = 20,
    double spreadRadius = 1,
  }) {
    return [
      // Inner tight glow
      BoxShadow(
        color: color.withValues(alpha: 0.6 * intensity),
        blurRadius: blurRadius * 0.4,
        spreadRadius: spreadRadius * 0.5,
      ),
      // Mid glow
      BoxShadow(
        color: color.withValues(alpha: 0.35 * intensity),
        blurRadius: blurRadius,
        spreadRadius: spreadRadius,
      ),
      // Outer soft glow
      BoxShadow(
        color: color.withValues(alpha: 0.15 * intensity),
        blurRadius: blurRadius * 2,
        spreadRadius: spreadRadius * 2,
      ),
    ];
  }

  /// Convenience preset: a subtle glow for cards / containers.
  static List<BoxShadow> neonGlowSubtle(Color color) =>
      neonGlow(color, intensity: 0.5, blurRadius: 14, spreadRadius: 0);

  /// Convenience preset: a strong glow for active / highlighted elements.
  static List<BoxShadow> neonGlowStrong(Color color) =>
      neonGlow(color, intensity: 1.2, blurRadius: 30, spreadRadius: 2);
}
