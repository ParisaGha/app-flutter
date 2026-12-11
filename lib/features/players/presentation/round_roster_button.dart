import 'package:flutter/material.dart';

import 'package:prove_it/core/constants/app_limits.dart';
import 'package:prove_it/features/account/data/party_account.dart';
import 'package:prove_it/features/account/presentation/friends_screen.dart';
import 'package:prove_it/features/games/shared/domain/game_style.dart';
import 'package:prove_it/features/monetization/data/party_store.dart';
import 'package:prove_it/features/players/data/player_groups_repository.dart';
import 'package:prove_it/features/players/presentation/group_buttons.dart';
import 'package:prove_it/features/players/presentation/player_screen.dart';

/// Shows who plays this round and opens the selection sheet.
class RoundRosterButton extends StatelessWidget {
  const RoundRosterButton({
    super.key,
    required this.game,
    required this.isGerman,
    required this.selected,
    required this.onChanged,
  });

  final GameStyle game;
  final bool isGerman;
  final Set<String> selected;
  final ValueChanged<Set<String>> onChanged;

  @override
  Widget build(BuildContext context) {
    final names = selected.join(', ');
    final enough = selected.length >= game.minimum;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        FilledButton.tonalIcon(
          icon: const Icon(Icons.groups_rounded),
          label: Text(isGerman ? 'Spieler verwalten' : 'Manage players'),
          onPressed: () => showModalBottomSheet<void>(
            context: context,
            isScrollControlled: true,
            useSafeArea: true,
            backgroundColor: game.background,
            builder: (_) => Theme(
              data: game.theme(context),
              child: _RoundRosterSheet(
                game: game,
                isGerman: isGerman,
                selected: selected,
                onChanged: onChanged,
              ),
            ),
          ),
        ),
        const SizedBox(height: 8),
        Text(
          enough
              ? (isGerman
                    ? '${selected.length} dabei: $names'
                    : '${selected.length} playing: $names')
              : (isGerman
                    ? '${selected.length} von ${game.minimum} Personen ausgewählt'
                    : '${selected.length} of ${game.minimum} players selected'),
          style: Theme.of(context).textTheme.bodySmall,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          textAlign: TextAlign.center,
        ),
      ],
    );
  }
}

class _RoundRosterSheet extends StatefulWidget {
  const _RoundRosterSheet({
    required this.game,
    required this.isGerman,
    required this.selected,
    required this.onChanged,
  });

  final GameStyle game;
  final bool isGerman;
  final Set<String> selected;
  final ValueChanged<Set<String>> onChanged;

  @override
  State<_RoundRosterSheet> createState() => _RoundRosterSheetState();
}

class _RoundRosterSheetState extends State<_RoundRosterSheet> {
  final _groupsRepository = PlayerGroupsRepository();
  late Set<String> _selected = {...widget.selected};
  List<String>? _players;
  PlayerGroups _groups = {};
  bool _loadFailed = false;

  String _t(String de, String en) => widget.isGerman ? de : en;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final current = await PartyAccount.playerNames();
      final saved = current;
      final groups = PartyStore.savesGroups
          ? await _groupsRepository.load()
          : <String, List<String>>{};
      if (!mounted) return;
      final previous = _players ?? saved;
      setState(() {
        _players = saved.toSet().toList();
        _groups = groups;
        _loadFailed = false;
      });
      _update({
        ..._selected,
        ...saved.where(
          (name) =>
              !previous.contains(name) &&
              (PartyAccount.client == null || PartyAccount.isGuest(name)),
        ),
      });
    } catch (_) {
      if (mounted) setState(() => _loadFailed = true);
    }
  }

  void _update(Set<String> names) {
    final ordered = _players!
        .where(names.contains)
        .take(AppLimits.maxPlayers)
        .toSet();
    setState(() => _selected = ordered);
    widget.onChanged(ordered);
  }

  Future<void> _editPlayers() async {
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => PartyAccount.client == null
            ? PlayerScreen(game: widget.game, isGerman: widget.isGerman)
            : FriendsScreen(isGerman: widget.isGerman, game: widget.game),
      ),
    );
    if (mounted) await _load();
  }

  @override
  Widget build(BuildContext context) {
    final players = _players;
    final theme = Theme.of(context);
    return FractionallySizedBox(
      heightFactor: 0.76,
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Icon(Icons.groups_rounded, color: widget.game.accent),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      _t('Spieler verwalten', 'Manage players'),
                      style: theme.textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  IconButton(
                    tooltip: _t('Schließen', 'Close'),
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(Icons.close_rounded),
                  ),
                ],
              ),
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  children: [
                    if (_loadFailed)
                      OutlinedButton(
                        onPressed: _load,
                        child: Text(_t('Erneut laden', 'Try again')),
                      )
                    else if (players == null)
                      const Center(child: CircularProgressIndicator())
                    else ...[
                      if (PartyStore.savesGroups)
                        GroupButtons(
                          groups: _groups,
                          players: players,
                          minimum: 1,
                          isGerman: widget.isGerman,
                          selection: _selected,
                          onSelect: _update,
                        ),
                      if (players.isEmpty)
                        Text(
                          _t(
                            'Du hast noch keine Spieler gespeichert.',
                            'No saved players yet.',
                          ),
                        )
                      else ...[
                        Text(
                          _t('Wer spielt mit?', 'Who is playing?'),
                          style: theme.textTheme.titleMedium,
                        ),
                        const SizedBox(height: 8),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: [
                            for (final player in players)
                              FilterChip(
                                label: Text(player),
                                selected: _selected.contains(player),
                                onSelected:
                                    !_selected.contains(player) &&
                                        _selected.length >= AppLimits.maxPlayers
                                    ? null
                                    : (selected) {
                                        final names = {..._selected};
                                        if (selected) {
                                          names.add(player);
                                        } else {
                                          names.remove(player);
                                        }
                                        _update(names);
                                      },
                              ),
                          ],
                        ),
                      ],
                    ],
                    const SizedBox(height: 20),
                    OutlinedButton.icon(
                      onPressed: _editPlayers,
                      icon: const Icon(Icons.edit_outlined),
                      label: Text(
                        _t(
                          'Spielerliste und Gruppen bearbeiten',
                          'Edit player list and groups',
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              FilledButton(
                onPressed: () => Navigator.pop(context),
                child: Text(_t('Fertig', 'Done')),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
