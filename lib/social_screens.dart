import 'package:flutter/material.dart';

import 'game_style.dart';
import 'party_account.dart';
import 'party_ads.dart';
import 'party_store.dart';
import 'player_groups.dart';
import 'player_screen.dart';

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
                      builder: (_) =>
                          PlayerScreen(game: widget.game, guestsOnly: true),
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
  late final Future<PlayerGroups> _groups = loadAccountGroups();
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
        await clearAccountGroups(account);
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
