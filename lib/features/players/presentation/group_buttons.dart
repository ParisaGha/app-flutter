import 'package:flutter/material.dart';

import 'package:prove_it/features/players/data/player_groups_repository.dart';

/// Quick selection buttons for saved groups above the player list.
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
