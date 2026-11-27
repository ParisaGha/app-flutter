import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'party_account.dart';
import 'party_store.dart';

typedef PlayerGroups = Map<String, List<String>>;

String get _groupsKey => PartyAccount.userId == null
    ? 'player_groups'
    : 'player_groups_${PartyAccount.userId}';

Future<PlayerGroups> loadAccountGroups() =>
    loadPlayerGroups(SharedPreferencesAsync());
Future<void> clearAccountGroups(String account) =>
    SharedPreferencesAsync().remove('player_groups_$account');

Future<PlayerGroups> loadPlayerGroups(SharedPreferencesAsync prefs) async {
  final stored = await prefs.getString(_groupsKey);
  if (stored == null) return {};
  final groups = jsonDecode(stored) as Map<String, dynamic>;
  return groups.map(
    (name, members) => MapEntry(name, List<String>.from(members as List)),
  );
}

class GroupButtons extends StatelessWidget {
  const GroupButtons({
    super.key,
    required this.groups,
    required this.players,
    required this.minimum,
    required this.isGerman,
    required this.onSelect,
    this.selection,
  });

  final PlayerGroups groups;
  final List<String> players;
  final int minimum;
  final bool isGerman;
  final ValueChanged<Set<String>> onSelect;
  final Set<String>? selection;

  @override
  Widget build(BuildContext context) {
    if (groups.isEmpty) return const SizedBox.shrink();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          isGerman ? 'Gespeicherte Gruppen' : 'Saved groups',
          style: Theme.of(context).textTheme.titleMedium,
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final group in groups.entries)
              _groupButton(
                group.key,
                group.value.where(players.contains).toSet(),
              ),
          ],
        ),
        const SizedBox(height: 16),
      ],
    );
  }

  Widget _groupButton(String name, Set<String> members) {
    final selected =
        selection?.length == members.length &&
        members.every((member) => selection?.contains(member) ?? false);
    return OutlinedButton.icon(
      onPressed: members.length < minimum ? null : () => onSelect(members),
      icon: Icon(selected ? Icons.check_rounded : Icons.groups_rounded),
      label: Text('$name (${members.length})'),
    );
  }
}

class GroupsScreen extends StatefulWidget {
  const GroupsScreen({
    super.key,
    required this.players,
    required this.isGerman,
  });

  final List<String> players;
  final bool isGerman;

  @override
  State<GroupsScreen> createState() => _GroupsScreenState();
}

class _GroupsScreenState extends State<GroupsScreen> {
  final _prefs = SharedPreferencesAsync();
  PlayerGroups? _groups;
  bool _working = false;
  bool _loadFailed = false;

  String _t(String de, String en) => widget.isGerman ? de : en;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final groups = await loadPlayerGroups(_prefs);
      if (mounted) setState(() => _groups = groups);
    } catch (_) {
      if (mounted) setState(() => _loadFailed = true);
    }
  }

  Future<void> _edit([String? name]) async {
    if (!PartyStore.savesGroups) return;
    setState(() => _working = true);
    final groups = _groups!;
    final result = await showDialog<_GroupEdit>(
      context: context,
      builder: (_) => _GroupDialog(
        players: widget.players,
        groups: groups,
        name: name,
        isGerman: widget.isGerman,
      ),
    );
    if (!mounted) return;

    try {
      if (result == null || !PartyStore.savesGroups) return;
      final updated = {...groups};
      if (name != null) updated.remove(name);
      if (result.members.isNotEmpty) updated[result.name] = result.members;
      await _prefs.setString(_groupsKey, jsonEncode(updated));
      if (mounted) setState(() => _groups = updated);
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              _t(
                'Gruppe konnte nicht gespeichert werden.',
                'Could not save the group.',
              ),
            ),
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _working = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final groups = _groups;
    return Scaffold(
      appBar: AppBar(title: Text(_t('Gruppen verwalten', 'Manage groups'))),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            if (_loadFailed)
              OutlinedButton(
                onPressed: () {
                  setState(() => _loadFailed = false);
                  _load();
                },
                child: Text(_t('Erneut laden', 'Try again')),
              )
            else if (groups == null)
              const Center(child: CircularProgressIndicator())
            else ...[
              FilledButton.icon(
                onPressed: _working || widget.players.length < 2
                    ? null
                    : () => _edit(),
                icon: const Icon(Icons.group_add_rounded),
                label: Text(_t('Gruppe anlegen', 'Create group')),
              ),
              if (widget.players.length < 2)
                Text(
                  _t(
                    'Lege zuerst mindestens zwei Spieler an.',
                    'Add at least two players first.',
                  ),
                ),
              for (final group in groups.entries)
                Card(
                  child: ListTile(
                    leading: const Icon(Icons.groups_rounded),
                    title: Text(group.key),
                    subtitle: Text(
                      group.value.where(widget.players.contains).join(', '),
                    ),
                    trailing: const Icon(Icons.edit_outlined),
                    onTap: _working ? null : () => _edit(group.key),
                  ),
                ),
            ],
          ],
        ),
      ),
    );
  }
}

class _GroupEdit {
  const _GroupEdit(this.name, this.members);
  final String name;
  final List<String> members;
}

class _GroupDialog extends StatefulWidget {
  const _GroupDialog({
    required this.players,
    required this.groups,
    required this.name,
    required this.isGerman,
  });

  final List<String> players;
  final PlayerGroups groups;
  final String? name;
  final bool isGerman;

  @override
  State<_GroupDialog> createState() => _GroupDialogState();
}

class _GroupDialogState extends State<_GroupDialog> {
  late String _name = widget.name ?? '';
  late final Set<String> _members = (widget.groups[widget.name] ?? [])
      .where(widget.players.contains)
      .toSet();

  String _t(String de, String en) => widget.isGerman ? de : en;

  @override
  Widget build(BuildContext context) {
    final name = _name.trim();
    final duplicate = widget.groups.keys.any(
      (key) => key != widget.name && key.toLowerCase() == name.toLowerCase(),
    );

    return AlertDialog(
      title: Text(
        widget.name == null
            ? _t('Neue Gruppe', 'New group')
            : _t('Gruppe bearbeiten', 'Edit group'),
      ),
      scrollable: true,
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          TextFormField(
            initialValue: _name,
            onChanged: (value) => setState(() => _name = value),
            decoration: InputDecoration(
              labelText: _t('Gruppenname', 'Group name'),
              errorText: duplicate
                  ? _t('Name bereits vergeben', 'Name already used')
                  : null,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            _t(
              'Wähle mindestens zwei Personen.',
              'Select at least two players.',
            ),
          ),
          for (final player in widget.players)
            CheckboxListTile(
              title: Text(player),
              value: _members.contains(player),
              onChanged: !_members.contains(player) && _members.length >= 20
                  ? null
                  : (selected) => setState(() {
                      if (selected == true) {
                        _members.add(player);
                      } else {
                        _members.remove(player);
                      }
                    }),
            ),
        ],
      ),
      actions: [
        if (widget.name != null)
          TextButton(
            onPressed: () async {
              final confirmed = await showDialog<bool>(
                context: context,
                builder: (context) => AlertDialog(
                  title: Text(_t('Gruppe löschen?', 'Delete group?')),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.pop(context),
                      child: Text(_t('Abbrechen', 'Cancel')),
                    ),
                    FilledButton(
                      onPressed: () => Navigator.pop(context, true),
                      child: Text(_t('Löschen', 'Delete')),
                    ),
                  ],
                ),
              );
              if (mounted && confirmed == true) {
                Navigator.pop(this.context, _GroupEdit(widget.name!, const []));
              }
            },
            child: Text(_t('Löschen', 'Delete')),
          ),
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(_t('Abbrechen', 'Cancel')),
        ),
        FilledButton(
          onPressed: name.isEmpty || duplicate || _members.length < 2
              ? null
              : () =>
                    Navigator.pop(context, _GroupEdit(name, _members.toList())),
          child: Text(_t('Speichern', 'Save')),
        ),
      ],
    );
  }
}
