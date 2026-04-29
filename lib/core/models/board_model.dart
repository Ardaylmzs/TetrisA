import 'dart:ui' show Color;

import '../../../core/constants.dart';
import 'tetromino.dart';

/// Pure-logic representation of the Tetris playing field.
///
/// The grid is stored as a 2-D list of nullable [Color] values.
/// `null` means the cell is empty; a non-null value is a locked block
/// painted in that colour.
///
/// All methods are side-effect-free and UI-independent.
class BoardModel {
  /// Creates an empty board using [GameConstants] dimensions.
  BoardModel()
      : grid = List.generate(
          GameConstants.totalRows,
          (_) => List<Color?>.filled(GameConstants.columns, null),
        );

  /// Creates a board from an existing [grid] (useful for testing / cloning).
  BoardModel.from(List<List<Color?>> source)
      : grid = [
          for (final row in source) [...row],
        ];

  /// The board state.
  ///
  /// Indexed as `grid[row][col]` where row 0 is the **top** of the
  /// buffer zone and `row == GameConstants.bufferRows` is the first
  /// visible row.
  final List<List<Color?>> grid;

  // ──────────────────────── Collision Detection ───────────────────────────

  /// Returns `true` when **every** cell in [cells] (absolute positions)
  /// is within bounds and not already occupied.
  ///
  /// Use this before moving or rotating a piece.
  bool isValidPlacement(List<(int row, int col)> cells) {
    for (final (row, col) in cells) {
      if (row < 0 || row >= GameConstants.totalRows) return false;
      if (col < 0 || col >= GameConstants.columns) return false;
      if (grid[row][col] != null) return false;
    }
    return true;
  }

  /// Convenience: checks if placing the [piece] at [originRow], [originCol]
  /// with the given [rotation] is valid.
  bool canPlace(
    Tetromino piece, {
    required int originRow,
    required int originCol,
    required int rotation,
  }) {
    return isValidPlacement(
      absoluteCells(piece, originRow: originRow, originCol: originCol, rotation: rotation),
    );
  }

  // ─────────────────────── Locking a Piece ────────────────────────────────

  /// Writes [piece] into the grid at the given origin & rotation.
  ///
  /// Call this once the piece can no longer move down.
  void lockPiece(
    Tetromino piece, {
    required int originRow,
    required int originCol,
    required int rotation,
  }) {
    for (final (row, col) in absoluteCells(
      piece,
      originRow: originRow,
      originCol: originCol,
      rotation: rotation,
    )) {
      grid[row][col] = piece.color;
    }
  }

  // ─────────────────────── Line Clearing ──────────────────────────────────

  /// Scans for completed rows, removes them, shifts everything above
  /// down, and returns the number of lines cleared.
  int clearFullRows() {
    int cleared = 0;

    // Walk from bottom to top so indices stay stable after removal.
    for (int row = GameConstants.totalRows - 1; row >= 0; row--) {
      if (_isRowFull(row)) {
        _removeRow(row);
        cleared++;
        // Re-check the same index because a new row shifted into it.
        row++;
      }
    }

    return cleared;
  }

  /// Returns `true` if every cell in [row] is occupied.
  bool _isRowFull(int row) {
    for (int col = 0; col < GameConstants.columns; col++) {
      if (grid[row][col] == null) return false;
    }
    return true;
  }

  /// Removes [row], shifts all rows above it down by one, and inserts a
  /// fresh empty row at the top.
  void _removeRow(int row) {
    grid.removeAt(row);
    grid.insert(0, List<Color?>.filled(GameConstants.columns, null));
  }

  // ─────────────────────── Board Queries ──────────────────────────────────

  /// Whether the board has any locked block inside the hidden buffer zone,
  /// which signals a game-over condition.
  bool get isTopOut {
    for (int row = 0; row < GameConstants.bufferRows; row++) {
      for (int col = 0; col < GameConstants.columns; col++) {
        if (grid[row][col] != null) return true;
      }
    }
    return false;
  }

  /// Resets every cell to `null`.
  void reset() {
    for (final row in grid) {
      row.fillRange(0, row.length, null);
    }
  }

  // ─────────────────────── Helpers ────────────────────────────────────────

  /// Converts a [piece]'s relative offsets into absolute board coordinates.
  static List<(int, int)> absoluteCells(
    Tetromino piece, {
    required int originRow,
    required int originCol,
    required int rotation,
  }) {
    return [
      for (final (dr, dc) in piece.cells(rotation))
        (originRow + dr, originCol + dc),
    ];
  }
}
