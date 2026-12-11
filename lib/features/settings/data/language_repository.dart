import 'package:prove_it/core/constants/storage_keys.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Repository for the selected UI language.
///
/// Only the app root reads and writes the language. Every screen gets
/// `isGerman` passed down, so the value is never read from storage twice.
class LanguageRepository {
  LanguageRepository({SharedPreferencesAsync? preferences})
    : _preferences = preferences ?? SharedPreferencesAsync();

  static const german = 'de';
  static const english = 'en';

  final SharedPreferencesAsync _preferences;

  /// Returns `'en'` if English was saved, otherwise `'de'`.
  Future<String> load() async {
    final saved = await _preferences.getString(StorageKeys.language);
    return saved == english ? english : german;
  }

  Future<void> save(String language) =>
      _preferences.setString(StorageKeys.language, language);
}
