import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:prove_it/core/constants/storage_keys.dart';
import 'package:prove_it/core/data/round_deck.dart';
import 'package:prove_it/features/games/bluff/data/question_bank_de.dart';
import 'package:prove_it/features/games/bluff/data/question_bank_en.dart';
import 'package:prove_it/features/games/bluff/presentation/bluff_setup_screen.dart';
import 'package:prove_it/features/games/bluff/presentation/question_screen.dart';
import 'package:prove_it/features/games/bomb/data/bomb_category_bank.dart';
import 'package:prove_it/features/games/bomb/presentation/bomb_screen.dart';
import 'package:prove_it/features/games/content_packs/friends_pack.dart';
import 'package:prove_it/features/games/imposter/data/imposter_word_bank.dart';
import 'package:prove_it/features/games/imposter/presentation/imposter_screen.dart';
import 'package:prove_it/features/games/shared/domain/game_style.dart';
import 'package:prove_it/features/games/shared/presentation/game_landing_screen.dart';
import 'package:prove_it/features/games/shared/presentation/party_round_layout.dart';
import 'package:prove_it/features/home/presentation/home_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';

void main() {
  const players = ['Ada', 'Ben', 'Cem'];

  setUp(() {
    SharedPreferencesAsyncPlatform.instance =
        InMemorySharedPreferencesAsync.withData({
          'players': players,
          'player_groups': '{"Duo":["Ada","Ben"]}',
        });
  });

  test('all three decks contain 300 distinct entries in each language', () {
    void check(List<String> entries) {
      expect(entries, hasLength(300));
      expect(
        entries.map((entry) => entry.trim().toLowerCase()).toSet(),
        hasLength(300),
      );
    }

    check(QuestionBank.questions);
    check(QuestionBankEn.questions);
    check(imposterWords.map((entry) => entry.$1).toList());
    check(imposterWords.map((entry) => entry.$2).toList());
    check(bombCategories.map((entry) => entry.$1).toList());
    check(bombCategories.map((entry) => entry.$2).toList());
    expect(
      imposterWords.every(
        (entry) => entry.$3.isNotEmpty && entry.$4.isNotEmpty,
      ),
      isTrue,
    );
  });

  test(
    'deck preserves old history across instances and starts a new cycle',
    () async {
      final prefs = SharedPreferencesAsync();
      await prefs.setStringList(StorageKeys.usedQuestions, ['0', 'invalid']);
      const keys = [StorageKeys.usedQuestions, 'imposter_test', 'bomb_test'];
      final contents = List.generate(300, (index) => '$index');

      for (final key in keys) {
        final seen = key == keys.first ? {'0'} : <String>{};
        String? last;
        while (seen.length < contents.length) {
          final next = await RoundDeck(key).draw(contents, (id) => id);
          expect(seen.add(next), isTrue);
          last = next;
        }
        final first = await RoundDeck(key).draw(contents, (id) => id);
        expect(first, isNot(last));
        expect(await prefs.getStringList(key), [first]);
      }

      final concurrent = await Future.wait(
        List.generate(
          30,
          (_) => RoundDeck('parallel').draw(contents, (id) => id),
        ),
      );
      expect(concurrent.toSet(), hasLength(30));
    },
  );

  test('the paid pack adds 40 new prompts to every game', () {
    expect(friendsQuestions, hasLength(40));
    expect(friendsWords, hasLength(40));
    expect(friendsCategories, hasLength(40));
    expect({
      ...QuestionBank.questions,
      ...friendsQuestions.map((row) => row.$1),
    }, hasLength(340));
    expect({
      ...QuestionBankEn.questions,
      ...friendsQuestions.map((row) => row.$2),
    }, hasLength(340));
    expect({
      ...imposterWords.map((row) => row.$1),
      ...friendsWords.map((row) => row.$1),
    }, hasLength(340));
    expect({
      ...imposterWords.map((row) => row.$2),
      ...friendsWords.map((row) => row.$2),
    }, hasLength(340));
    expect({
      ...bombCategories.map((row) => row.$1),
      ...friendsCategories.map((row) => row.$1),
    }, hasLength(340));
    expect({
      ...bombCategories.map((row) => row.$2),
      ...friendsCategories.map((row) => row.$2),
    }, hasLength(340));
  });

  Future<void> tap(WidgetTester tester, String label) async {
    final target = find.text(label);
    await Scrollable.ensureVisible(tester.element(target), alignment: 0.35);
    await tester.pumpAndSettle();
    await tester.tap(target.hitTestable());
    await tester.pumpAndSettle();
  }

  testWidgets('home opens each game and lets a group select its players', (
    tester,
  ) async {
    final navigator = GlobalKey<NavigatorState>();
    await tester.pumpWidget(
      MaterialApp(
        navigatorKey: navigator,
        home: HomeScreen(language: 'de', onLanguageChanged: (_) {}),
      ),
    );

    Future<void> open(GameStyle game) async {
      final card = find.byKey(ValueKey(game));
      await tester.ensureVisible(card);
      await tester.tap(card);
      await tester.pumpAndSettle();
    }

    Future<void> back() async {
      navigator.currentState!.pop();
      await tester.pumpAndSettle();
    }

    await tap(tester, 'Spieler verwalten');
    await tap(tester, 'Gruppen verwalten');
    await tap(tester, 'Gruppe anlegen');
    await tester.enterText(find.byType(TextFormField), 'Partycrew');
    await tap(tester, 'Ada');
    await tap(tester, 'Ben');
    await tap(tester, 'Speichern');
    expect(find.text('Partycrew'), findsOneWidget);
    await back();
    await back();

    await open(GameStyle.bluff);
    expect(find.byType(BluffSetupScreen), findsOneWidget);
    await tap(tester, 'Spiel starten');
    expect(find.byType(QuestionScreen), findsOneWidget);
    await back();
    await back();

    await open(GameStyle.imposter);
    expect(find.byType(FilterChip), findsNothing);
    expect(
      tester
          .widget<DropdownButton<int>>(find.byType(DropdownButton<int>))
          .onChanged,
      isNull,
    );
    await tap(tester, 'Spieler verwalten');
    expect(find.byType(FilterChip), findsNWidgets(3));
    await tap(tester, 'Spielerliste und Gruppen bearbeiten');
    expect(find.text('Gruppen verwalten'), findsOneWidget);
    await back();
    await tap(tester, 'Cem');
    await tap(tester, 'Fertig');
    final startButton = find.ancestor(
      of: find.text('Spiel starten'),
      matching: find.byWidgetPredicate((widget) => widget is FilledButton),
    );
    expect(tester.widget<FilledButton>(startButton).onPressed, isNull);
    await tap(tester, 'Spieler verwalten');
    await tap(tester, 'Cem');
    await tap(tester, 'Fertig');
    await tap(tester, 'Spiel starten');
    expect(find.byType(ImposterScreen), findsOneWidget);
    await back();
    await back();

    await open(GameStyle.bomb);
    await tap(tester, 'Spieler verwalten');
    await tap(tester, 'Partycrew (2)');
    await tap(tester, 'Fertig');
    await tap(tester, 'Spiel starten');
    expect(tester.widget<BombScreen>(find.byType(BombScreen)).players, [
      'Ada',
      'Ben',
    ]);
    expect(find.text('Handy weitergeben'), findsOneWidget);
    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('imposter hides each role and resolves the group vote', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(393, 850));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    const roundPlayers = ['Ada', 'Ben', 'Cem', 'Dana'];
    await tester.pumpWidget(
      const MaterialApp(
        home: ImposterScreen(players: roundPlayers, isGerman: true),
      ),
    );

    await tester.pumpAndSettle();
    String? imposter;
    for (final name in roundPlayers) {
      expect(find.text('Handy an $name geben'), findsOneWidget);
      expect(find.text('Du bist der Imposter'), findsNothing);
      await tap(tester, 'Rolle anzeigen');
      expect(find.textContaining('Hinweis: '), findsNothing);
      if (find.text('Du bist der Imposter').evaluate().isNotEmpty) {
        expect(imposter, isNull);
        imposter = name;
      }
      await tap(tester, 'Rolle verdecken');
    }

    expect(imposter, isNotNull);
    await tap(tester, 'Zur Abstimmung');
    final innocent = roundPlayers.firstWhere((player) => player != imposter);
    await tap(tester, innocent);
    await tap(tester, 'Rauswählen');
    expect(find.text('$innocent ist raus'), findsOneWidget);
    await tap(tester, 'Nächste Hinweisrunde');
    await tap(tester, 'Zur Abstimmung');
    expect(find.widgetWithText(OutlinedButton, innocent), findsNothing);
    await tap(tester, imposter!);
    await tap(tester, 'Rauswählen');
    expect(find.text('Die Gruppe gewinnt!'), findsOneWidget);
    await tap(tester, 'Neue Runde');
    expect(find.text('Handy an Ada geben'), findsOneWidget);
  });

  testWidgets('four players can use two imposters with a private hint', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(393, 850));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    const roundPlayers = ['Ada', 'Ben', 'Cem', 'Dana'];
    SharedPreferencesAsyncPlatform.instance =
        InMemorySharedPreferencesAsync.withData({'players': roundPlayers});

    await tester.pumpWidget(
      const MaterialApp(
        home: GameLandingScreen(game: GameStyle.imposter, isGerman: true),
      ),
    );
    await tester.pumpAndSettle();

    await tap(tester, 'Hinweis für Imposter');
    final countMenu = find.byType(DropdownButton<int>);
    await tester.ensureVisible(countMenu);
    await tester.tap(countMenu);
    await tester.pumpAndSettle();
    await tester.tap(find.text('2').last);
    await tester.pumpAndSettle();
    await tap(tester, 'Spiel starten');

    final imposters = <String>[];
    final hints = <String>{};
    final hint = find.textContaining('Hinweis: ');
    for (final name in roundPlayers) {
      expect(hint, findsNothing);
      await tap(tester, 'Rolle anzeigen');
      if (find.text('Du bist der Imposter').evaluate().isNotEmpty) {
        imposters.add(name);
        hints.add(tester.widget<Text>(hint).data!);
      } else {
        expect(hint, findsNothing);
      }
      await tap(tester, 'Rolle verdecken');
    }
    expect(imposters, hasLength(2));
    expect(hints, hasLength(1));

    for (final (index, name) in imposters.indexed) {
      await tap(tester, 'Zur Abstimmung');
      await tap(tester, name);
      await tap(tester, 'Rauswählen');
      if (index == 0) await tap(tester, 'Nächste Hinweisrunde');
    }
    expect(find.text('Die Gruppe gewinnt!'), findsOneWidget);
  });

  testWidgets('bomb timer ends the round for the current holder', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(home: BombScreen(players: players, isGerman: false)),
    );

    await tester.pumpAndSettle();
    String currentPlayer() => players.singleWhere(
      (name) => find.textContaining('$name is up.').evaluate().isNotEmpty,
    );

    String heading() =>
        tester.widget<PartyRoundLayout>(find.byType(PartyRoundLayout)).heading;
    final category = heading();
    final firstPlayer = currentPlayer();
    await tap(tester, 'Pass the phone');
    final nextPlayer =
        players[(players.indexOf(firstPlayer) + 1) % players.length];
    expect(currentPlayer(), nextPlayer);
    expect(heading(), category);

    await tester.pump(const Duration(seconds: 9));
    expect(find.text('Pass the phone'), findsOneWidget);
    await tester.pump(const Duration(seconds: 81));
    expect(
      find.textContaining('$nextPlayer had the bomb and loses the round.'),
      findsOneWidget,
    );
    expect(find.text('BOOM! The bomb exploded'), findsOneWidget);
    expect(find.textContaining('Category: $category'), findsOneWidget);
    expect(find.text('Pass the phone'), findsNothing);
    final prefs = SharedPreferencesAsync();
    const usedKey = StorageKeys.usedBombCategories;
    expect(await prefs.getStringList(usedKey), hasLength(1));

    await tap(tester, 'New round');
    await tap(tester, 'Cancel');
    expect(find.textContaining('Category: $category'), findsOneWidget);
    expect(await prefs.getStringList(usedKey), hasLength(1));

    await tap(tester, 'New round');
    await tap(tester, 'Start round');
    expect(find.text('Pass the phone'), findsOneWidget);
    expect(heading(), isNot(category));
    expect(await prefs.getStringList(usedKey), hasLength(2));

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(seconds: 90));
    expect(tester.takeException(), isNull);
  });
}
