import 'dart:ui' show Color;

import '../../config/theme/app_colors.dart';

/// The 7 standard Tetromino shapes.
///
/// Each shape carries its four rotation-state coordinate matrices
/// and a neon [Color] sourced from [AppColors].
///
/// Coordinates are relative offsets `(row, col)` from the piece's
/// logical origin. Rotation index 0 is the spawn orientation.
enum Tetromino {
  // ─────────────────────────── I ──────────────────────────────────────────
  I(
    rotations: [
      [(-1, 0), (0, 0), (1, 0), (2, 0)],
      [(0, -1), (0, 0), (0, 1), (0, 2)],
      [(-1, 0), (0, 0), (1, 0), (2, 0)],
      [(0, -1), (0, 0), (0, 1), (0, 2)],
    ],
    color: AppColors.pieceI,
  ),

  // ─────────────────────────── J ──────────────────────────────────────────
  J(
    rotations: [
      [(-1, -1), (-1, 0), (0, 0), (1, 0)],
      [(0, -1), (0, 0), (0, 1), (-1, 1)],
      [(-1, 0), (0, 0), (1, 0), (1, 1)],
      [(0, -1), (0, 0), (0, 1), (1, -1)],
    ],
    color: AppColors.pieceJ,
  ),

  // ─────────────────────────── L ──────────────────────────────────────────
  L(
    rotations: [
      [(-1, 0), (0, 0), (1, 0), (1, -1)],
      [(0, -1), (0, 0), (0, 1), (1, 1)],
      [(-1, 0), (-1, 1), (0, 0), (1, 0)],
      [(-1, -1), (0, -1), (0, 0), (0, 1)],
    ],
    color: AppColors.pieceL,
  ),

  // ─────────────────────────── O ──────────────────────────────────────────
  O(
    rotations: [
      [(0, 0), (0, 1), (1, 0), (1, 1)],
      [(0, 0), (0, 1), (1, 0), (1, 1)],
      [(0, 0), (0, 1), (1, 0), (1, 1)],
      [(0, 0), (0, 1), (1, 0), (1, 1)],
    ],
    color: AppColors.pieceO,
  ),

  // ─────────────────────────── S ──────────────────────────────────────────
  S(
    rotations: [
      [(0, 0), (0, 1), (1, -1), (1, 0)],
      [(-1, 0), (0, 0), (0, 1), (1, 1)],
      [(0, 0), (0, 1), (1, -1), (1, 0)],
      [(-1, 0), (0, 0), (0, 1), (1, 1)],
    ],
    color: AppColors.pieceS,
  ),

  // ─────────────────────────── T ──────────────────────────────────────────
  T(
    rotations: [
      [(-1, 0), (0, -1), (0, 0), (0, 1)],
      [(-1, 0), (0, 0), (0, 1), (1, 0)],
      [(0, -1), (0, 0), (0, 1), (1, 0)],
      [(-1, 0), (0, -1), (0, 0), (1, 0)],
    ],
    color: AppColors.pieceT,
  ),

  // ─────────────────────────── Z ──────────────────────────────────────────
  Z(
    rotations: [
      [(0, -1), (0, 0), (1, 0), (1, 1)],
      [(-1, 1), (0, 0), (0, 1), (1, 0)],
      [(0, -1), (0, 0), (1, 0), (1, 1)],
      [(-1, 1), (0, 0), (0, 1), (1, 0)],
    ],
    color: AppColors.pieceZ,
  );

  const Tetromino({
    required this.rotations,
    required this.color,
  });

  /// The four rotation states.
  ///
  /// Each state is a `List<(int row, int col)>` of 4 relative offsets
  /// from the piece origin.
  final List<List<(int, int)>> rotations;

  /// The neon colour used to render this piece & its glow.
  final Color color;

  /// Number of rotation states (always 4, but handy for modular arithmetic).
  int get rotationCount => rotations.length;

  /// Returns the cell offsets for the given [rotationIndex].
  ///
  /// The index wraps automatically so callers can increment freely.
  List<(int, int)> cells(int rotationIndex) =>
      rotations[rotationIndex % rotationCount];
}
