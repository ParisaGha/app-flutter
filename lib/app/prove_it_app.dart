import 'package:flutter/material.dart';

import 'package:prove_it/app/app_theme.dart';
import 'package:prove_it/features/account/presentation/account_gate.dart';
import 'package:prove_it/features/home/presentation/home_screen.dart';
import 'package:prove_it/features/settings/data/language_repository.dart';

/// Root widget: owns the selected language and the `MaterialApp`.
///
/// The language is the only app-wide UI state. It is passed down as
/// `isGerman` (lifting state up) instead of every screen reading storage.
class ProveItApp extends StatefulWidget {
  const ProveItApp({super.key, this.languageRepository});

  /// Optional for tests. Defaults to the real `SharedPreferences` storage.
  final LanguageRepository? languageRepository;

  @override
  State<ProveItApp> createState() => _ProveItAppState();
}

class _ProveItAppState extends State<ProveItApp> {
  late final LanguageRepository _languages =
      widget.languageRepository ?? LanguageRepository();

  String _language = LanguageRepository.german;

  @override
  void initState() {
    super.initState();
    _loadLanguage();
  }

  Future<void> _loadLanguage() async {
    final savedLanguage = await _languages.load();

    if (!mounted) return;

    setState(() {
      _language = savedLanguage;
    });
  }

  Future<void> _changeLanguage(String language) async {
    setState(() {
      _language = language;
    });

    await _languages.save(language);
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'PROVE IT!',
      theme: AppTheme.dark,
      home: AccountGate(
        isGerman: _language == LanguageRepository.german,
        home: HomeScreen(
          language: _language,
          onLanguageChanged: _changeLanguage,
        ),
      ),
    );
  }
}
