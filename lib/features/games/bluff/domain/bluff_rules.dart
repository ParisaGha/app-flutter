import 'dart:math';

/// Rules of "Prove It!" without any Flutter code.
abstract final class BluffRules {
  /// Minimum number of players for one round.
  static const minPlayers = 3;

  /// Upper limit for judges, independent of the player count.
  static const maxJudgeLimit = 5;

  /// Suggested number of judges for [playerCount] players.
  static int recommendedJudges(int playerCount) {
    if (playerCount <= 5) return 1;
    if (playerCount <= 8) return 2;
    if (playerCount <= 11) return 3;
    if (playerCount <= 14) return 4;
    return 5;
  }

  /// Highest allowed judge count: at least two players must stay non-judges.
  static int maxJudges(int playerCount) {
    final available = playerCount - 2;
    if (available < 1) return 1;
    if (available > maxJudgeLimit) return maxJudgeLimit;
    return available;
  }

  /// Draws the judges and the real one for a round.
  static BluffRoles drawRoles(
    List<String> players,
    int judgeCount, {
    Random? random,
  }) {
    final rng = random ?? Random();
    final shuffled = List<String>.from(players)..shuffle(rng);
    final judges = shuffled.take(judgeCount).toList();
    final candidates = players.where((name) => !judges.contains(name)).toList();
    final realOne = candidates[rng.nextInt(candidates.length)];
    return BluffRoles(judges: judges, candidates: candidates, realOne: realOne);
  }
}

/// Roles of one round: who judges, who is a suspect, who tells the truth.
class BluffRoles {
  const BluffRoles({
    required this.judges,
    required this.candidates,
    required this.realOne,
  });

  final List<String> judges;

  /// All non-judges. Each of them claims to have written the answer.
  final List<String> candidates;

  /// The candidate whose answer is shown.
  final String realOne;
}
