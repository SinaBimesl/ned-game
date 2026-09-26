/// Where a round currently stands. Shared by every game mode so the result and
/// level-complete screens can treat all modes the same way.
enum GameStatus {
  /// Waiting on the player.
  playing,

  /// The current word or round was just solved; waiting to advance.
  stepSolved,

  /// Every step in the level was solved.
  levelComplete,

  /// Lives ran out.
  gameOver,
}
