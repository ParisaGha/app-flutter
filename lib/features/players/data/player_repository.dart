import 'package:prove_it/core/constants/storage_keys.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Repository for the player names saved on this device.
///
/// Without an account these are all players. With an account they are the
/// guests who play without their own profile.
class PlayerRepository {
  PlayerRepository({SharedPreferencesAsync? preferences})
    : _preferences = preferences ?? SharedPreferencesAsync();

  final SharedPreferencesAsync _preferences;

  Future<List<String>> load() async =>
      await _preferences.getStringList(StorageKeys.players) ?? [];

  Future<void> save(List<String> players) =>
      _preferences.setStringList(StorageKeys.players, players);
}
