/// Rules of "Imposter" without any Flutter code.
abstract final class ImposterRules {
  /// Highest allowed imposter count: one below four players, else half.
  static int maxImposters(int playerCount) =>
      playerCount < 4 ? 1 : playerCount ~/ 2;

  /// The round ends when every imposter is out or the imposters hold at
  /// least half of the remaining seats.
  static bool isRoundOver({
    required int remainingImposters,
    required int activePlayers,
  }) => remainingImposters == 0 || remainingImposters * 2 >= activePlayers;
}

/// Phases of an imposter round (State pattern).
///
/// The screen shows a different text and different buttons for each phase.
enum ImposterPhase { handoff, reveal, discussion, vote, eliminated, result }
