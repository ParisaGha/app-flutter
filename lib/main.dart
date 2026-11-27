import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'account_gate.dart';
import 'game_selection_screen.dart';
import 'game_style.dart';
import 'party_account.dart';
import 'party_store.dart';
import 'player_screen.dart';
import 'settings_screen.dart';
import 'social_screens.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await PartyAccount.initialize();
  runApp(const ProveItApp());
}

class ProveItApp extends StatefulWidget {
  const ProveItApp({super.key});

  @override
  State<ProveItApp> createState() => _ProveItAppState();
}

class _ProveItAppState extends State<ProveItApp> {
  final SharedPreferencesAsync _prefs = SharedPreferencesAsync();

  String _language = 'de';

  @override
  void initState() {
    super.initState();
    _loadLanguage();
  }

  Future<void> _loadLanguage() async {
    final savedLanguage = await _prefs.getString('language');

    if (!mounted) return;

    setState(() {
      _language = savedLanguage == 'en' ? 'en' : 'de';
    });
  }

  Future<void> _changeLanguage(String language) async {
    setState(() {
      _language = language;
    });

    await _prefs.setString('language', language);
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'PROVE IT!',
      theme: ThemeData(
        useMaterial3: true,
        brightness: Brightness.dark,
        scaffoldBackgroundColor: const Color(0xFF171124),
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFFB388FF),
          brightness: Brightness.dark,
        ),
      ),
      home: AccountGate(
        isGerman: _language == 'de',
        home: HomeScreen(
          language: _language,
          onLanguageChanged: _changeLanguage,
        ),
      ),
    );
  }
}

class HomeScreen extends StatelessWidget {
  const HomeScreen({
    super.key,
    required this.language,
    required this.onLanguageChanged,
  });

  final String language;
  final ValueChanged<String> onLanguageChanged;

  bool get isGerman => language == 'de';

  void _open(BuildContext context, Widget page) {
    Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => page));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          isGerman ? 'WAS SPIELEN WIR?' : 'WHAT ARE WE PLAYING?',
          style: const TextStyle(
            fontWeight: FontWeight.w900,
            letterSpacing: 0.7,
          ),
        ),
        actions: [
          if (PartyAccount.client != null) ...[
            IconButton(
              tooltip: isGerman ? 'Mein Profil' : 'My profile',
              icon: const Icon(Icons.account_circle_outlined),
              onPressed: () =>
                  _open(context, ProfileScreen(isGerman: isGerman)),
            ),
          ],
          IconButton(
            tooltip: isGerman ? 'Einstellungen' : 'Settings',
            icon: const Icon(Icons.settings_rounded),
            onPressed: () => _open(
              context,
              SettingsScreen(
                language: language,
                onLanguageChanged: onLanguageChanged,
              ),
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 580),
            child: ListView(
              padding: const EdgeInsets.fromLTRB(18, 16, 18, 24),
              children: [
                FilledButton.tonalIcon(
                  onPressed: () => _open(
                    context,
                    PartyAccount.client == null
                        ? const PlayerScreen()
                        : FriendsScreen(isGerman: isGerman),
                  ),
                  icon: const Icon(Icons.groups_rounded),
                  label: Text(
                    isGerman ? 'Spieler verwalten' : 'Manage players',
                  ),
                ),
                if (PartyAccount.client != null)
                  OutlinedButton.icon(
                    onPressed: () =>
                        _open(context, PlusScreen(isGerman: isGerman)),
                    icon: const Icon(Icons.star_outline),
                    label: const Text('Prove It Plus'),
                  ),
                const SizedBox(height: 14),
                for (final game in GameStyle.values)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: Semantics(
                      button: true,
                      onTap: () => _open(
                        context,
                        GameLandingScreen(game: game, isGerman: isGerman),
                      ),
                      label: game.title(isGerman),
                      excludeSemantics: true,
                      key: ValueKey(game),
                      child: Material(
                        borderRadius: BorderRadius.circular(22),
                        clipBehavior: Clip.antiAlias,
                        child: Ink(
                          child: Stack(
                            children: [
                              GameArt(
                                game: game,
                                isGerman: isGerman,
                                compact: true,
                                showArrow: true,
                              ),
                              Positioned.fill(
                                child: Material(
                                  type: MaterialType.transparency,
                                  child: InkWell(
                                    onTap: () => _open(
                                      context,
                                      GameLandingScreen(
                                        game: game,
                                        isGerman: isGerman,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
