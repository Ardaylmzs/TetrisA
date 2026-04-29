import 'package:equatable/equatable.dart';

/// Direction for piece movement.
enum MoveDirection { left, right, down }

/// Events that drive the [GameBloc].
sealed class GameEvent extends Equatable {
  const GameEvent();

  @override
  List<Object?> get props => [];
}

/// The player pressed "Play" — initialise / restart.
final class GameStarted extends GameEvent {
  const GameStarted();
}

/// The periodic game-loop timer fired (gravity tick).
final class GameTick extends GameEvent {
  const GameTick();
}

/// The player moved the current piece.
final class PieceMoved extends GameEvent {
  const PieceMoved(this.direction);

  final MoveDirection direction;

  @override
  List<Object?> get props => [direction];
}

/// The player rotated the current piece (clockwise).
final class PieceRotated extends GameEvent {
  const PieceRotated();
}

/// Hard-drop: instant drop to the lowest valid row.
final class PieceHardDropped extends GameEvent {
  const PieceHardDropped();
}

/// Pause the game.
final class GamePaused extends GameEvent {
  const GamePaused();
}

/// Resume the game from pause.
final class GameResumed extends GameEvent {
  const GameResumed();
}

/// Full reset — return to initial state.
final class GameReset extends GameEvent {
  const GameReset();
}
