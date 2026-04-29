import 'dart:convert';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '/core/models/score_entry.dart';

// ═══════════════════════════════════════════════════════════════════════════
//  Events
// ═══════════════════════════════════════════════════════════════════════════

/// Base class for leaderboard events.
sealed class LeaderboardEvent extends Equatable {
  const LeaderboardEvent();

  @override
  List<Object?> get props => [];
}

/// Load all scores from local storage.
final class LoadScores extends LeaderboardEvent {
  const LoadScores();
}

/// Add a new score and persist it.
final class AddScore extends LeaderboardEvent {
  const AddScore(this.entry);

  final ScoreEntry entry;

  @override
  List<Object?> get props => [entry];
}

/// Clear every stored score.
final class ClearScores extends LeaderboardEvent {
  const ClearScores();
}

// ═══════════════════════════════════════════════════════════════════════════
//  States
// ═══════════════════════════════════════════════════════════════════════════

/// Base class for leaderboard states.
sealed class LeaderboardState extends Equatable {
  const LeaderboardState();

  @override
  List<Object?> get props => [];
}

/// Initial state before any loading.
final class LeaderboardInitial extends LeaderboardState {
  const LeaderboardInitial();
}

/// Scores are being loaded from storage.
final class LeaderboardLoading extends LeaderboardState {
  const LeaderboardLoading();
}

/// Scores loaded successfully.
final class LeaderboardLoaded extends LeaderboardState {
  const LeaderboardLoaded(this.scores);

  /// Entries sorted in descending order by score.
  final List<ScoreEntry> scores;

  @override
  List<Object?> get props => [scores];
}

/// Something went wrong.
final class LeaderboardError extends LeaderboardState {
  const LeaderboardError(this.message);

  final String message;

  @override
  List<Object?> get props => [message];
}

// ═══════════════════════════════════════════════════════════════════════════
//  BLoC
// ═══════════════════════════════════════════════════════════════════════════

/// Manages loading and persisting [ScoreEntry] objects via
/// [SharedPreferences].
class LeaderboardBloc extends Bloc<LeaderboardEvent, LeaderboardState> {
  LeaderboardBloc() : super(const LeaderboardInitial()) {
    on<LoadScores>(_onLoad);
    on<AddScore>(_onAdd);
    on<ClearScores>(_onClear);
  }

  /// SharedPreferences key for the JSON-encoded score list.
  static const _storageKey = 'leaderboard_scores';

  // ─────────────────────── Event Handlers ─────────────────────────────────

  Future<void> _onLoad(
    LoadScores event,
    Emitter<LeaderboardState> emit,
  ) async {
    emit(const LeaderboardLoading());
    try {
      final scores = await _readScores();
      emit(LeaderboardLoaded(scores));
    } catch (e) {
      emit(LeaderboardError('Failed to load scores: $e'));
    }
  }

  Future<void> _onAdd(
    AddScore event,
    Emitter<LeaderboardState> emit,
  ) async {
    try {
      final current = await _readScores();
      current.add(event.entry);
      current.sort((a, b) => b.score.compareTo(a.score));
      await _writeScores(current);
      emit(LeaderboardLoaded(current));
    } catch (e) {
      emit(LeaderboardError('Failed to save score: $e'));
    }
  }

  Future<void> _onClear(
    ClearScores event,
    Emitter<LeaderboardState> emit,
  ) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(_storageKey);
      emit(const LeaderboardLoaded([]));
    } catch (e) {
      emit(LeaderboardError('Failed to clear scores: $e'));
    }
  }

  // ─────────────────────── Storage Helpers ─────────────────────────────────

  Future<List<ScoreEntry>> _readScores() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_storageKey);
    if (raw == null || raw.isEmpty) return [];

    final List<dynamic> decoded = jsonDecode(raw) as List<dynamic>;
    final scores = decoded
        .map((e) => ScoreEntry.fromJson(e as Map<String, dynamic>))
        .toList()
      ..sort((a, b) => b.score.compareTo(a.score));

    return scores;
  }

  Future<void> _writeScores(List<ScoreEntry> scores) async {
    final prefs = await SharedPreferences.getInstance();
    final encoded = jsonEncode(scores.map((e) => e.toJson()).toList());
    await prefs.setString(_storageKey, encoded);
  }
}
