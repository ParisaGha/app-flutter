import 'dart:convert';

import 'package:prove_it/core/constants/storage_keys.dart';
import 'package:prove_it/features/account/data/party_account.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Group name mapped to the names of its members.
typedef PlayerGroups = Map<String, List<String>>;

/// Repository for saved player groups.
///
/// Groups are stored locally as JSON. Each signed-in account gets its own
/// key, so two accounts on one phone never see each other's groups.
class PlayerGroupsRepository {
  PlayerGroupsRepository({SharedPreferencesAsync? preferences})
    : _preferences = preferences ?? SharedPreferencesAsync();

  final SharedPreferencesAsync _preferences;

  String get _key {
    final account = PartyAccount.userId;
    return account == null
        ? StorageKeys.playerGroups
        : StorageKeys.playerGroupsOf(account);
  }

  Future<PlayerGroups> load() async {
    final stored = await _preferences.getString(_key);
    if (stored == null) return {};
    final groups = jsonDecode(stored) as Map<String, dynamic>;
    return groups.map(
      (name, members) => MapEntry(name, List<String>.from(members as List)),
    );
  }

  Future<void> save(PlayerGroups groups) =>
      _preferences.setString(_key, jsonEncode(groups));

  /// Deletes the groups of [accountId], for example after account deletion.
  Future<void> clearAccount(String accountId) =>
      _preferences.remove(StorageKeys.playerGroupsOf(accountId));
}
