import 'package:flutter/material.dart';

import 'package:prove_it/core/constants/app_limits.dart';
import 'package:prove_it/features/account/data/party_account.dart';
import 'package:prove_it/features/account/presentation/friends_screen.dart';
import 'package:prove_it/features/account/presentation/profile_screen.dart';
import 'package:prove_it/features/games/shared/domain/game_style.dart';
import 'package:prove_it/features/games/shared/presentation/game_art.dart';
import 'package:prove_it/features/games/shared/presentation/game_landing_screen.dart';
import 'package:prove_it/features/monetization/presentation/plus_screen.dart';
import 'package:prove_it/features/players/presentation/player_screen.dart';
import 'package:prove_it/features/settings/data/language_repository.dart';
import 'package:prove_it/features/settings/presentation/settings_screen.dart';

/// Start screen: game cards, player management, profile and settings.
class HomeScreen extends StatelessWidget {
  const HomeScreen({
    super.key,
    required this.language,
    required this.onLanguageChanged,
  });

  final String language;
  final ValueChanged<String> onLanguageChanged;

  bool get isGerman => language == LanguageRepository.german;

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
            constraints: const BoxConstraints(
              maxWidth: AppLimits.contentMaxWidth,
            ),
            child: ListView(
              padding: const EdgeInsets.fromLTRB(18, 16, 18, 24),
              children: [
                FilledButton.tonalIcon(
                  onPressed: () => _open(
                    context,
                    PartyAccount.client == null
                        ? PlayerScreen(isGerman: isGerman)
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
