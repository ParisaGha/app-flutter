import 'dart:math';

import 'package:shared_preferences/shared_preferences.dart';

/// Draws each entry once per cycle. Give each game its own key and use the
/// same stable ID for every translation of an entry.
class RoundDeck {
  RoundDeck(this.storageKey, {SharedPreferencesAsync? preferences})
    : _preferences = preferences ?? SharedPreferencesAsync();

  final String storageKey;
  final SharedPreferencesAsync _preferences;
  static final _pending = <String, Future<void>>{};
  static final _random = Random();

  Future<T> draw<T>(List<T> entries, String Function(T) idOf) async {
    final previous = _pending[storageKey] ?? Future<void>.value();
    final draw = previous.then((_) => _draw(entries, idOf));
    final completed = draw.then<void>(
      (_) {},
      onError: (Object _, StackTrace _) {},
    );
    _pending[storageKey] = completed;
    try {
      return await draw;
    } finally {
      if (identical(_pending[storageKey], completed)) {
        _pending.remove(storageKey);
      }
    }
  }

  Future<T> _draw<T>(List<T> entries, String Function(T) idOf) async {
    final byId = {for (final entry in entries) idOf(entry): entry};
    if (byId.isEmpty || byId.length != entries.length) {
      throw ArgumentError('The deck needs at least one entry and unique IDs.');
    }

    final stored = await _preferences.getStringList(storageKey) ?? [];
    final used = stored.where(byId.containsKey).toSet();
    var available = byId.keys.where((id) => !used.contains(id)).toList();
    if (available.isEmpty) {
      final last = used.last;
      available = byId.keys
          .where((id) => byId.length == 1 || id != last)
          .toList();
      used.clear();
    }
    final picked = available[_random.nextInt(available.length)];
    await _preferences.setStringList(storageKey, [...used, picked]);
    return byId[picked] as T;
  }
}
