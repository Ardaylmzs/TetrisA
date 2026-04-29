import 'package:equatable/equatable.dart';

/// A single leaderboard entry.
///
/// Immutable data class backed by [Equatable] for value-based
/// equality. Includes JSON serialisation helpers for local
/// storage or Firebase integration.
class ScoreEntry extends Equatable {
  const ScoreEntry({
    required this.playerName,
    required this.score,
    required this.date,
  });

  /// Display name of the player.
  final String playerName;

  /// Final score achieved.
  final int score;

  /// Date & time the score was recorded.
  final DateTime date;

  // ─────────────────────── JSON Serialisation ─────────────────────────────

  /// Creates a [ScoreEntry] from a JSON-compatible map.
  factory ScoreEntry.fromJson(Map<String, dynamic> json) {
    return ScoreEntry(
      playerName: json['playerName'] as String,
      score: json['score'] as int,
      date: DateTime.parse(json['date'] as String),
    );
  }

  /// Converts this entry to a JSON-compatible map.
  Map<String, dynamic> toJson() {
    return {
      'playerName': playerName,
      'score': score,
      'date': date.toIso8601String(),
    };
  }

  // ─────────────────────── Equatable ──────────────────────────────────────

  @override
  List<Object?> get props => [playerName, score, date];

  @override
  String toString() =>
      'ScoreEntry(playerName: $playerName, score: $score, date: $date)';
}
