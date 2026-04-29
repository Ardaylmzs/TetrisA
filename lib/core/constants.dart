/// Game-wide constants for the Tetris app.
///
/// Covers grid dimensions, scoring rules, speed / level
/// progression, and miscellaneous gameplay values.
class GameConstants {
  GameConstants._();

  // ─────────────────────── Grid Dimensions ────────────────────────────────
  static const int columns = 10;
  static const int rows = 20;

  /// Number of hidden rows above the visible grid for piece spawning.
  static const int bufferRows = 2;

  /// Total rows including the hidden buffer zone.
  static const int totalRows = rows + bufferRows;

  // ─────────────────────── Scoring Rules ──────────────────────────────────
  /// Points awarded per number of lines cleared simultaneously.
  ///  • 1 line  → 100
  ///  • 2 lines → 300
  ///  • 3 lines → 500
  ///  • 4 lines → 800  (Tetris!)
  static const Map<int, int> lineScores = {
    1: 100,
    2: 300,
    3: 500,
    4: 800,
  };

  /// Bonus points for a soft-drop (per cell).
  static const int softDropScore = 1;

  /// Bonus points for a hard-drop (per cell).
  static const int hardDropScore = 2;

  /// Lines required to advance one level.
  static const int linesPerLevel = 10;

  // ────────────────────── Speed / Tick Timing ─────────────────────────────
  /// The starting game-tick interval (milliseconds) at level 1.
  static const int initialTickMs = 800;

  /// The absolute minimum tick interval (ms) – the game never goes faster.
  static const int minTickMs = 100;

  /// Multiplier applied to the tick interval on each level-up.
  ///
  /// Example at default values:
  ///   Level 1 → 800 ms
  ///   Level 2 → 720 ms  (800 × 0.9)
  ///   Level 3 → 648 ms  (720 × 0.9)
  ///   …and so on until [minTickMs].
  static const double speedMultiplier = 0.9;

  // ─────────────────── Convenience Helpers ────────────────────────────────

  /// Returns the tick interval (ms) for the given [level] (1-based).
  static int tickMsForLevel(int level) {
    final ms = (initialTickMs * _pow(speedMultiplier, level - 1)).round();
    return ms < minTickMs ? minTickMs : ms;
  }

  /// Returns the score for clearing [lines] lines at the given [level].
  static int scoreForLines(int lines, {int level = 1}) {
    return (lineScores[lines] ?? 0) * level;
  }

  /// Simple double power — avoids importing `dart:math` for one call.
  static double _pow(double base, int exp) {
    double result = 1.0;
    for (int i = 0; i < exp; i++) {
      result *= base;
    }
    return result;
  }
}
