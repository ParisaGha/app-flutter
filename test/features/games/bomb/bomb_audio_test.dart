import 'dart:async';

import 'package:audioplayers/audioplayers.dart';
import 'package:audioplayers_platform_interface/audioplayers_platform_interface.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:prove_it/features/games/bomb/presentation/bomb_screen.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';

/// Audio platform whose players never report "prepared".
///
/// This keeps `AudioPlayer.play` waiting, like a slow device does while the
/// sound file is still being prepared.
class _NeverPreparedPlatform extends Fake
    implements AudioplayersPlatformInterface {
  final _events = <String, StreamController<AudioEvent>>{};

  @override
  Future<void> create(String playerId) async {
    _events[playerId] = StreamController<AudioEvent>.broadcast();
  }

  @override
  Stream<AudioEvent> getEventStream(String playerId) =>
      _events[playerId]!.stream;

  @override
  Future<void> setSourceUrl(
    String playerId,
    String url, {
    bool? isLocal,
    String? mimeType,
  }) async {}

  @override
  Future<void> stop(String playerId) async {}

  @override
  Future<void> release(String playerId) async {}

  @override
  Future<int?> getCurrentPosition(String playerId) async => 0;

  @override
  Future<int?> getDuration(String playerId) async => null;

  @override
  Future<void> dispose(String playerId) async {
    await _events.remove(playerId)?.close();
  }
}

class _FakeGlobalPlatform extends Fake
    implements GlobalAudioplayersPlatformInterface {
  @override
  Future<void> init() async {}

  @override
  Stream<GlobalAudioEvent> getGlobalEventStream() => const Stream.empty();
}

/// Skips copying the asset to a temporary file, which needs `path_provider`.
class _FakeAudioCache extends AudioCache {
  @override
  Future<String> loadPath(String fileName) async => '/fake/$fileName';
}

void main() {
  setUp(() {
    SharedPreferencesAsyncPlatform.instance =
        InMemorySharedPreferencesAsync.empty();
    AudioplayersPlatformInterface.instance = _NeverPreparedPlatform();
    GlobalAudioplayersPlatformInterface.instance = _FakeGlobalPlatform();
    AudioCache.instance = _FakeAudioCache();
  });

  // Regression: leaving right after the explosion disposed the player while
  // the sound was still being prepared. `audioplayers` then threw
  // "Stream closed before it got prepared" as an uncaught error.
  testWidgets('leaving while the bomb sound is prepared throws no error', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: BombScreen(players: ['Ada', 'Ben'], isGerman: false),
      ),
    );
    await tester.pumpAndSettle();

    // Advance in small steps so the audio preparation timeout never fires.
    final boom = find.text('BOOM! The bomb exploded');
    for (var second = 0; second < 91 && boom.evaluate().isEmpty; second++) {
      await tester.pump(const Duration(seconds: 1));
    }
    expect(boom, findsOneWidget);

    // Leave at once: dispose() frees the player while play() still waits.
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));

    expect(tester.takeException(), isNull);
  });
}
