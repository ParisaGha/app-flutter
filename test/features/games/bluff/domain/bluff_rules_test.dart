import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:prove_it/features/games/bluff/domain/bluff_rules.dart';

void main() {
  group('BluffRules.recommendedJudges', () {
    test('grows by one judge every three players', () {
      expect(BluffRules.recommendedJudges(3), 1);
      expect(BluffRules.recommendedJudges(5), 1);
      expect(BluffRules.recommendedJudges(6), 2);
      expect(BluffRules.recommendedJudges(9), 3);
      expect(BluffRules.recommendedJudges(12), 4);
      expect(BluffRules.recommendedJudges(20), 5);
    });
  });

  group('BluffRules.maxJudges', () {
    test('keeps at least two non-judges', () {
      expect(BluffRules.maxJudges(3), 1);
      expect(BluffRules.maxJudges(4), 2);
      expect(BluffRules.maxJudges(6), 4);
    });

    test('never returns less than one or more than five', () {
      expect(BluffRules.maxJudges(0), 1);
      expect(BluffRules.maxJudges(20), BluffRules.maxJudgeLimit);
    });
  });

  group('BluffRules.drawRoles', () {
    const players = ['Ada', 'Ben', 'Cem', 'Dana', 'Eli'];

    test('splits players into judges and candidates', () {
      final roles = BluffRules.drawRoles(players, 2, random: Random(7));

      expect(roles.judges, hasLength(2));
      expect(roles.candidates, hasLength(3));
      expect({...roles.judges, ...roles.candidates}, players.toSet());
      expect(roles.judges.any(roles.candidates.contains), isFalse);
    });

    test('the real one is always a candidate', () {
      for (var seed = 0; seed < 50; seed++) {
        final roles = BluffRules.drawRoles(players, 1, random: Random(seed));
        expect(roles.candidates, contains(roles.realOne));
      }
    });
  });
}
