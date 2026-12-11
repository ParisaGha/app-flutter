import 'package:flutter/material.dart';

import 'package:prove_it/features/account/data/party_account.dart';
import 'package:prove_it/features/account/domain/account_models.dart';
import 'package:prove_it/features/games/shared/domain/game_style.dart';
import 'package:prove_it/features/monetization/data/party_ads.dart';
import 'package:prove_it/features/monetization/data/party_store.dart';
import 'package:prove_it/features/monetization/presentation/plus_screen.dart';
import 'package:prove_it/features/players/data/player_groups_repository.dart';

/// Own profile: scores, Plus statistics, sign-out and account deletion.
class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key, required this.isGerman});
  final bool isGerman;
  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  late Future<String?> _name = PartyAccount.username();
  late Future<List<RoundResult>> _results = PartyAccount.results();
  late final Future<List<ProfileName>> _roster = PartyAccount.gameRoster();
  final _groupsRepository = PlayerGroupsRepository();
  late final Future<PlayerGroups> _groups = _groupsRepository.load();
  String? _selectedGroup;
  bool _busy = false;
  String _t(String de, String en) => widget.isGerman ? de : en;

  Future<void> _leave({bool delete = false}) async {
    String? password;
    if (delete) {
      var input = '';
      password = await showDialog<String>(
        context: context,
        builder: (context) => AlertDialog(
          title: Text(
            _t('Konto dauerhaft löschen?', 'Delete account permanently?'),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                _t(
                  'Profil, Freundschaften und eigene Ergebnisse werden gelöscht. Ein Store-Abo verwaltest du separat im Store.',
                  'Your profile, friends, and results are deleted. Manage any subscription separately in your app store.',
                ),
              ),
              TextField(
                obscureText: true,
                onChanged: (value) => input = value,
                decoration: InputDecoration(
                  labelText: _t('Passwort bestätigen', 'Confirm password'),
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text(_t('Abbrechen', 'Cancel')),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(context, input),
              child: Text(_t('Konto löschen', 'Delete account')),
            ),
          ],
        ),
      );
      if (!mounted || password == null || password.isEmpty) return;
    }
    setState(() => _busy = true);
    try {
      if (delete) {
        final account = PartyAccount.userId!;
        await PartyAccount.deleteAccount(password!);
        await _groupsRepository.clearAccount(account);
        await PartyAccount.clearPendingRounds(account);
      }
      await PartyAccount.auth.signOut();
      PartyStore.clear();
      if (mounted) Navigator.of(context).pop();
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              _t(
                'Aktion fehlgeschlagen. Versuche es erneut.',
                'Action failed. Please try again.',
              ),
            ),
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text(_t('Mein Profil', 'My profile'))),
    body: ListView(
      padding: const EdgeInsets.all(20),
      children: [
        FutureBuilder(
          future: _name,
          builder: (_, snapshot) => Text(
            snapshot.data == null
                ? _t('Benutzerprofil', 'User profile')
                : '@${snapshot.data}',
            style: Theme.of(context).textTheme.headlineSmall,
          ),
        ),
        const SizedBox(height: 12),
        FutureBuilder<List<RoundResult>>(
          future: _results,
          builder: (_, snapshot) {
            if (snapshot.connectionState != ConnectionState.done) {
              return const LinearProgressIndicator();
            }
            if (snapshot.hasError) {
              return OutlinedButton(
                onPressed: () => setState(() {
                  _name = PartyAccount.username();
                  _results = PartyAccount.results();
                }),
                child: Text(_t('Profil neu laden', 'Reload profile')),
              );
            }
            final results = snapshot.data ?? [];
            return ValueListenableBuilder(
              valueListenable: PartyStore.access,
              builder: (_, _, _) => Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (final game in GameStyle.values)
                    Card(
                      child: ListTile(
                        leading: Icon(game.icon, color: game.accent),
                        title: Text(game.title(widget.isGerman)),
                        subtitle: Text(
                          _t('Persönlicher Score', 'Personal score'),
                        ),
                        trailing: Text(
                          '${results.where((r) => r.game == game.name && r.won).length}',
                        ),
                      ),
                    ),
                  if (PartyStore.hasPlus) ...[
                    const SizedBox(height: 18),
                    Text(
                      _t('Spielstatistik', 'Game statistics'),
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    FutureBuilder(
                      future: _groups,
                      builder: (_, groupState) {
                        final groups = groupState.data ?? {};
                        return FutureBuilder(
                          future: _roster,
                          builder: (_, rosterState) {
                            final people = {
                              for (final person
                                  in rosterState.data ?? <ProfileName>[])
                                person.name: person.id,
                            };
                            final group = groups[_selectedGroup];
                            final groupIds = group
                                ?.map((name) => people[name])
                                .toSet();
                            final filtered = groupIds == null
                                ? results
                                : results
                                      .where(
                                        (r) =>
                                            r.crew.length == groupIds.length &&
                                            r.crew.every(groupIds.contains),
                                      )
                                      .toList();
                            return Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                if (groups.isNotEmpty)
                                  DropdownButton<String>(
                                    value: groups.containsKey(_selectedGroup)
                                        ? _selectedGroup
                                        : '',
                                    onChanged: (value) =>
                                        setState(() => _selectedGroup = value),
                                    items: [
                                      DropdownMenuItem(
                                        value: '',
                                        child: Text(
                                          _t('Alle Gruppen', 'All groups'),
                                        ),
                                      ),
                                      for (final name in groups.keys)
                                        DropdownMenuItem(
                                          value: name,
                                          child: Text(name),
                                        ),
                                    ],
                                  ),
                                for (final game in GameStyle.values)
                                  ListTile(
                                    title: Text(game.title(widget.isGerman)),
                                    trailing: Text(
                                      '${filtered.where((r) => r.game == game.name && r.won).length} / ${filtered.where((r) => r.game == game.name).length} ${_t('gewonnen', 'won')}',
                                    ),
                                  ),
                                ListTile(
                                  title: Text(
                                    _t(
                                      'Siege als Imposter',
                                      'Wins as an imposter',
                                    ),
                                  ),
                                  trailing: Text(
                                    '${filtered.where((r) => r.role == 'imposter' && r.won).length}',
                                  ),
                                ),
                                ListTile(
                                  title: Text(
                                    _t(
                                      'Als Imposter enttarnt',
                                      'Caught as an imposter',
                                    ),
                                  ),
                                  trailing: Text(
                                    '${filtered.where((r) => r.role == 'imposter' && r.eliminated).length}',
                                  ),
                                ),
                                ListTile(
                                  title: Text(
                                    _t(
                                      'Bombe gehabt',
                                      'Held the bomb at the end',
                                    ),
                                  ),
                                  trailing: Text(
                                    '${filtered.where((r) => r.game == 'bomb' && r.eliminated).length}',
                                  ),
                                ),
                                for (final result in filtered.take(20))
                                  ListTile(
                                    dense: true,
                                    title: Text(
                                      GameStyle.values
                                          .byName(result.game)
                                          .title(widget.isGerman),
                                    ),
                                    subtitle: Text(
                                      MaterialLocalizations.of(context)
                                          .formatMediumDate(result.date),
                                    ),
                                    trailing: Text(
                                      result.won
                                          ? _t('Sieg', 'Win')
                                          : _t('Verloren', 'Loss'),
                                    ),
                                  ),
                              ],
                            );
                          },
                        );
                      },
                    ),
                  ] else
                    OutlinedButton.icon(
                      icon: const Icon(Icons.lock_outline),
                      onPressed: () => Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => PlusScreen(isGerman: widget.isGerman),
                        ),
                      ),
                      label: Text(
                        _t(
                          'Spielstatistik mit Plus',
                          'Game statistics with Plus',
                        ),
                      ),
                    ),
                ],
              ),
            );
          },
        ),
        ValueListenableBuilder(
          valueListenable: PartyAds.privacyRequired,
          builder: (_, required, _) => required
              ? OutlinedButton(
                  onPressed: PartyAds.privacyOptions,
                  child: Text(_t('Werbe-Datenschutz', 'Ad privacy')),
                )
              : const SizedBox.shrink(),
        ),
        TextButton(
          onPressed: _busy ? null : _leave,
          child: Text(_t('Abmelden', 'Sign out')),
        ),
        TextButton(
          onPressed: _busy ? null : () => _leave(delete: true),
          child: Text(_t('Konto löschen', 'Delete account')),
        ),
      ],
    ),
  );
}
