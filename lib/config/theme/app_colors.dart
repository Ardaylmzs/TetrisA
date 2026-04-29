import 'package:flutter/material.dart';

/// Neon-themed color palette for the Tetris app.
///
/// All colors follow a deep-dark background with vivid neon accents
/// designed to evoke a retro-arcade / cyberpunk atmosphere.
class AppColors {
  AppColors._(); // prevent instantiation

  // ───────────────────────── Background & Surface ─────────────────────────
  static const Color background = Color(0xFF0D0D1A);
  static const Color surface = Color(0xFF13132B);
  static const Color surfaceVariant = Color(0xFF1A1A3E);
  static const Color surfaceLight = Color(0xFF222250);

  // ──────────────────────── Neon Accent Colors ────────────────────────────
  static const Color neonCyan = Color(0xFF00F0FF);
  static const Color neonMagenta = Color(0xFFFF00E5);
  static const Color neonLime = Color(0xFF39FF14);
  static const Color neonOrange = Color(0xFFFF6B00);
  static const Color neonYellow = Color(0xFFFFE600);
  static const Color neonPurple = Color(0xFFBF00FF);
  static const Color neonPink = Color(0xFFFF2D78);
  static const Color neonBlue = Color(0xFF2979FF);

  // ──────────────────── Tetromino Piece Colors ────────────────────────────
  /// I-piece  — cyan
  static const Color pieceI = neonCyan;

  /// O-piece  — yellow
  static const Color pieceO = neonYellow;

  /// T-piece  — purple
  static const Color pieceT = neonPurple;

  /// S-piece  — lime / green
  static const Color pieceS = neonLime;

  /// Z-piece  — magenta / red-pink
  static const Color pieceZ = neonMagenta;

  /// J-piece  — blue
  static const Color pieceJ = neonBlue;

  /// L-piece  — orange
  static const Color pieceL = neonOrange;

  // ──────────────────────── UI / Utility Colors ───────────────────────────
  static const Color textPrimary = Color(0xFFF0F0FF);
  static const Color textSecondary = Color(0xFFA0A0C0);
  static const Color gridLine = Color(0x22FFFFFF);
  static const Color overlay = Color(0xCC0D0D1A);
  static const Color error = Color(0xFFFF4444);
  static const Color success = neonLime;

  // ──────────────────── Glow Opacity Helpers ──────────────────────────────
  /// Returns [color] at the given [opacity] — handy for glow layers.
  static Color withGlow(Color color, [double opacity = 0.45]) =>
      color.withValues(alpha: opacity);
}
