import 'package:flutter/material.dart';

import 'package:prove_it/features/account/data/party_account.dart';
import 'package:prove_it/features/account/domain/account_models.dart';
import 'package:prove_it/features/games/shared/domain/game_style.dart';
import 'package:prove_it/features/monetization/data/party_store.dart';
import 'package:prove_it/features/monetization/presentation/plus_screen.dart';
import 'package:prove_it/features/players/presentation/groups_screen.dart';
import 'package:prove_it/features/players/presentation/player_screen.dart';

/// Online player management: guests, user search and friend requests.
class FriendsScreen extends StatefulWidget {
  const FriendsScreen({
    super.key,
    required this.isGerman,
    this.game = GameStyle.bluff,
  });
  final bool isGerman;
  final GameStyle game;
  @override
  State<FriendsScreen> createState() => _FriendsScreenState();
}

class _FriendsScreenState extends State<FriendsScreen> {
  final _query = TextEditingController();
  late Future<List<Friendship>> _friends = PartyAccount.friendships();
  Future<List<ProfileName>>? _matches;
  bool _busy = false;
  String _t(String de, String en) => widget.isGerman ? de : en;

  @override
  void dispose() {
    _query.dispose();
    super.dispose();
  }

  void _search() {
    final query = _query.text.trim().toLowerCase();
    if (!RegExp(r'^[a-z0-9_]{2,24}$').hasMatch(query)) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            _t(
              'Gib mindestens zwei Zeichen des Benutzernamens ein.',
              'Enter at least two characters of the username.',
            ),
          ),
        ),
      );
      return;
    }
    setState(() => _matches = PartyAccount.search(query));
  }

  Future<void> _change(Future<void> Function() action) async {
    setState(() => _busy = true);
    try {
      await action();
      if (mounted) setState(() => _friends = PartyAccount.friendships());
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              _t(
                'Die Anfrage konnte nicht gespeichert werden.',
                'Could not save the request.',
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
  Widget build(BuildContext context) {
    final theme = widget.game.theme(context);
    return Theme(
      data: theme,
      child: Scaffold(
        appBar: AppBar(
          title: Text(_t('Spieler verwalten', 'Manage players')),
          actions: [
            IconButton(
              tooltip: _t('Aktualisieren', 'Refresh'),
              onPressed: _busy
                  ? null
                  : () => setState(() => _friends = PartyAccount.friendships()),
              icon: const Icon(Icons.refresh),
            ),
          ],
        ),
        body: FutureBuilder<List<Friendship>>(
          future: _friends,
          builder: (_, state) {
            final friends = state.data ?? [];
            final known = {for (final friend in friends) friend.profile.id};
            return ListView(
              padding: const EdgeInsets.all(18),
              children: [
                FilledButton.tonalIcon(
                  icon: const Icon(Icons.person_add_alt_1_rounded),
                  label: Text(
                    _t('Gastspieler hinzufügen', 'Add guest players'),
                  ),
                  onPressed: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => PlayerScreen(
                        game: widget.game,
                        isGerman: widget.isGerman,
                        guestsOnly: true,
                      ),
                    ),
                  ),
                ),
                Text(
                  _t(
                    'Gäste können ohne Konto mitspielen.',
                    'Guests can play without an account.',
                  ),
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: _query,
                  onSubmitted: (_) => _search(),
                  decoration: InputDecoration(
                    labelText: _t('Benutzername suchen', 'Search username'),
                  ),
                ),
                FilledButton.icon(
                  onPressed: _search,
                  icon: const Icon(Icons.search),
                  label: Text(_t('Suchen', 'Search')),
                ),
                if (_matches != null)
                  FutureBuilder<List<ProfileName>>(
                    future: _matches,
                    builder: (_, matches) {
                      if (matches.connectionState != ConnectionState.done) {
                        return const LinearProgressIndicator();
                      }
                      if (matches.hasError) {
                        return Text(
                          _t('Suche fehlgeschlagen.', 'Search failed.'),
                        );
                      }
                      final profiles = matches.data ?? [];
                      if (profiles.isEmpty) {
                        return Text(_t('Keine Treffer.', 'No results.'));
                      }
                      return Column(
                        children: [
                          for (final person in profiles)
                            ListTile(
                              title: Text(person.name),
                              trailing: OutlinedButton(
                                onPressed: _busy || known.contains(person.id)
                                    ? null
                                    : () => _change(
                                        () => PartyAccount.invite(person.id),
                                      ),
                                child: Text(
                                  known.contains(person.id)
                                      ? _t('Hinzugefügt', 'Added')
                                      : _t('Anfragen', 'Request'),
                                ),
                              ),
                            ),
                        ],
                      );
                    },
                  ),
                const SizedBox(height: 20),
                Text(
                  _t('Freunde und Anfragen', 'Friends and requests'),
                  style: theme.textTheme.titleMedium,
                ),
                if (state.connectionState != ConnectionState.done)
                  const LinearProgressIndicator()
                else if (state.hasError)
                  OutlinedButton(
                    onPressed: () =>
                        setState(() => _friends = PartyAccount.friendships()),
                    child: Text(_t('Erneut laden', 'Reload')),
                  )
                else if (friends.isEmpty)
                  Text(
                    _t(
                      'Du hast noch keine Freundschaftsanfragen.',
                      'No requests yet.',
                    ),
                  ),
                for (final friend in friends)
                  Card(
                    child: ListTile(
                      title: Text(friend.profile.name),
                      subtitle: Text(
                        friend.accepted
                            ? _t('Befreundet', 'Friends')
                            : friend.incoming
                            ? _t('Eingehende Anfrage', 'Incoming request')
                            : _t('Anfrage gesendet', 'Request sent'),
                      ),
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          if (friend.incoming && !friend.accepted)
                            IconButton(
                              tooltip: _t('Annehmen', 'Accept'),
                              icon: const Icon(Icons.check),
                              onPressed: _busy
                                  ? null
                                  : () => _change(
                                      () => PartyAccount.accept(friend.id),
                                    ),
                            ),
                          IconButton(
                            tooltip: _t('Entfernen', 'Remove'),
                            icon: const Icon(Icons.close),
                            onPressed: _busy
                                ? null
                                : () => _change(
                                    () => PartyAccount.removeFriendship(
                                      friend.id,
                                    ),
                                  ),
                          ),
                        ],
                      ),
                    ),
                  ),
                const SizedBox(height: 16),
                ValueListenableBuilder(
                  valueListenable: PartyStore.access,
                  builder: (_, _, _) => FilledButton.tonalIcon(
                    icon: Icon(
                      PartyStore.hasPlus ? Icons.groups : Icons.lock_outline,
                    ),
                    label: Text(_t('Gruppen verwalten', 'Manage groups')),
                    onPressed: () async {
                      if (!PartyStore.hasPlus) {
                        await Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (_) =>
                                PlusScreen(isGerman: widget.isGerman),
                          ),
                        );
                        return;
                      }
                      try {
                        final players = await PartyAccount.playerNames();
                        if (!context.mounted || !PartyStore.hasPlus) return;
                        await Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (_) => Theme(
                              data: theme,
                              child: GroupsScreen(
                                players: players,
                                isGerman: widget.isGerman,
                              ),
                            ),
                          ),
                        );
                      } catch (_) {
                        if (context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(
                                _t(
                                  'Gruppen konnten nicht geladen werden.',
                                  'Could not load groups.',
                                ),
                              ),
                            ),
                          );
                        }
                      }
                    },
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
