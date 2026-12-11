/// Central list of every key the app writes to `SharedPreferences`.
///
/// Keeping the keys in one place prevents typos and makes it obvious which
/// data lives on the device. Never rename a value here without a migration:
/// existing installs would lose their saved data.
abstract final class StorageKeys {
  /// Selected UI language: `'de'` or `'en'`.
  static const language = 'language';

  /// Locally saved player names (guests when signed in).
  static const players = 'players';

  /// Stable IDs for guest players, stored as a JSON map `name -> id`.
  static const guestPlayerIds = 'guest_player_ids';

  /// Saved player groups without an account.
  static const playerGroups = 'player_groups';

  /// Saved player groups of one account.
  static String playerGroupsOf(String accountId) => 'player_groups_$accountId';

  /// Round results that still have to be uploaded for [hostId].
  static String pendingRoundsOf(String hostId) =>
      'spark_pending_rounds_$hostId';

  /// Already drawn question IDs (Prove It!).
  static const usedQuestions = 'prove_it_used_question_ids_v1';

  /// Already drawn secret words (Imposter).
  static const usedImposterWords = 'imposter_used_words_v1';

  /// Already drawn categories (Wer hat die Bombe?).
  static const usedBombCategories = 'bomb_used_categories_v1';
}
