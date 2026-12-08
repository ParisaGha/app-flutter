import 'package:flutter_test/flutter_test.dart';
import 'package:prove_it/features/games/imposter/domain/imposter_rules.dart';

void main() {
  group('ImposterRules.maxImposters', () {
    test('allows one imposter below four players', () {
      expect(ImposterRules.maxImposters(3), 1);
    });

    test('allows up to half of the players from four on', () {
      expect(ImposterRules.maxImposters(4), 2);
      expect(ImposterRules.maxImposters(7), 3);
      expect(ImposterRules.maxImposters(10), 5);
    });
  });

  group('ImposterRules.isRoundOver', () {
    test('ends when no imposter is left', () {
      expect(
        ImposterRules.isRoundOver(remainingImposters: 0, activePlayers: 5),
        isTrue,
      );
    });

    test('ends when imposters hold half of the seats', () {
      expect(
        ImposterRules.isRoundOver(remainingImposters: 1, activePlayers: 2),
        isTrue,
      );
      expect(
        ImposterRules.isRoundOver(remainingImposters: 2, activePlayers: 4),
        isTrue,
      );
    });

    test('continues while the group has the majority', () {
      expect(
        ImposterRules.isRoundOver(remainingImposters: 1, activePlayers: 3),
        isFalse,
      );
    });
  });
}
