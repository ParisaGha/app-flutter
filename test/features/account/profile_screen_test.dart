import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:prove_it/features/account/domain/account_models.dart';
import 'package:prove_it/features/account/presentation/profile_screen.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';

final _bombWin = RoundResult(
  'bomb',
  true,
  const ['host', 'ada'],
  'player',
  false,
  DateTime(2026, 12, 9),
);

/// Controls cache, server and upload of the profile from the test.
class _FakeProfileData {
  _FakeProfileData({required this.cached, required this.server});

  final List<RoundResult> cached;
  final List<RoundResult> server;
  final upload = Completer<void>();
  bool pendingAfterUpload = false;
  int serverLoads = 0;

  Future<List<RoundResult>> load({bool fromCache = false}) async {
    if (fromCache) return cached;
    serverLoads++;
    return server;
  }

  Widget screen() => MaterialApp(
    home: ProfileScreen(
      isGerman: false,
      loadResults: load,
      syncResults: () => upload.future,
      hasPendingResults: () async => pendingAfterUpload,
      loadName: () async => 'tester',
    ),
  );
}

String _bombScore(WidgetTester tester) {
  final tile = tester.widget<ListTile>(
    find
        .ancestor(
          of: find.text('Who has the bomb?'),
          matching: find.byType(ListTile),
        )
        .first,
  );
  return (tile.trailing! as Text).data!;
}

void main() {
  setUp(() {
    SharedPreferencesAsyncPlatform.instance =
        InMemorySharedPreferencesAsync.empty();
  });

  // Regression: the profile waited for the upload and showed only a progress
  // bar while the connection was down.
  testWidgets('shows cached scores while the upload is still open', (
    tester,
  ) async {
    final data = _FakeProfileData(cached: [_bombWin], server: [_bombWin]);
    await tester.pumpWidget(data.screen());
    await tester.pump();

    expect(find.byType(LinearProgressIndicator), findsNothing);
    expect(_bombScore(tester), '1');
    expect(find.text('Syncing results …'), findsOneWidget);
    expect(data.serverLoads, 0);
  });

  testWidgets('replaces the cached list once after the upload', (tester) async {
    final otherWin = RoundResult(
      'bomb',
      true,
      const ['host', 'ben'],
      'player',
      false,
      DateTime(2026, 12, 9, 12),
    );
    final data = _FakeProfileData(
      cached: [_bombWin],
      server: [otherWin, _bombWin],
    );
    await tester.pumpWidget(data.screen());
    await tester.pump();
    expect(_bombScore(tester), '1');

    data.upload.complete();
    await tester.pumpAndSettle();

    expect(_bombScore(tester), '2');
    expect(data.serverLoads, 1);
    expect(find.text('Syncing results …'), findsNothing);
    expect(find.text('Some results are not synced yet.'), findsNothing);
  });

  testWidgets('a result in cache and on the server counts once', (
    tester,
  ) async {
    final data = _FakeProfileData(cached: [_bombWin], server: [_bombWin]);
    await tester.pumpWidget(data.screen());
    await tester.pump();

    data.upload.complete();
    await tester.pumpAndSettle();

    expect(_bombScore(tester), '1');
  });

  testWidgets('keeps a hint while rounds still wait for the server', (
    tester,
  ) async {
    final data = _FakeProfileData(cached: [], server: [])
      ..pendingAfterUpload = true;
    await tester.pumpWidget(data.screen());
    await tester.pump();

    data.upload.complete();
    await tester.pumpAndSettle();

    expect(_bombScore(tester), '0');
    expect(find.text('Some results are not synced yet.'), findsOneWidget);
  });
}
