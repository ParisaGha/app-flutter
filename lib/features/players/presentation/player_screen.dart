import 'package:flutter/material.dart';

import 'package:prove_it/core/constants/app_limits.dart';
import 'package:prove_it/features/games/shared/domain/game_style.dart';
import 'package:prove_it/features/players/data/player_repository.dart';
import 'package:prove_it/features/players/presentation/groups_screen.dart';

/// Offline player list. With an account it manages guests only.
class PlayerScreen extends StatefulWidget {
  const PlayerScreen({
    super.key,
    required this.isGerman,
    this.game = GameStyle.bluff,
    this.guestsOnly = false,
  });

  final bool isGerman;

  final bool guestsOnly;

  final GameStyle game;

  @override
  State<PlayerScreen> createState() => _PlayerScreenState();
}

class _PlayerScreenState extends State<PlayerScreen> {
  final TextEditingController _nameController = TextEditingController();

  final _repository = PlayerRepository();

  List<String> _players = [];

  bool _isLoading = true;
  bool _isSaving = false;

  bool get isGerman => widget.isGerman;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  // Gespeicherte Spieler laden
  Future<void> _loadData() async {
    final savedPlayers = await _repository.load();

    if (!mounted) return;

    setState(() {
      _players = savedPlayers;
      _isLoading = false;
    });
  }

  // Spieler dauerhaft speichern
  Future<void> _savePlayers() => _repository.save(_players);

  // Neuen Spieler hinzufügen
  Future<void> _addPlayer() async {
    final name = _nameController.text.trim();

    if (_isLoading || _isSaving || name.isEmpty) {
      return;
    }

    if (_players.length >= AppLimits.maxPlayers) {
      _showMessage(
        isGerman
            ? 'Maximal 20 Spieler erlaubt.'
            : 'A maximum of 20 players is allowed.',
      );
      return;
    }

    if (_players.any((player) => player.toLowerCase() == name.toLowerCase())) {
      _showMessage(
        isGerman
            ? 'Dieser Name ist bereits vorhanden.'
            : 'This name already exists.',
      );
      return;
    }

    setState(() {
      _players.add(name);
      _nameController.clear();
      _isSaving = true;
    });

    try {
      await _savePlayers();
    } catch (_) {
      if (mounted) {
        setState(() {
          _players.remove(name);
        });

        _showMessage(
          isGerman
              ? 'Spieler konnte nicht gespeichert werden.'
              : 'Could not save player.',
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isSaving = false;
        });
      }
    }
  }

  // Spieler entfernen
  Future<void> _removePlayer(int index) async {
    if (_isSaving || index >= _players.length) {
      return;
    }

    final removedName = _players[index];

    setState(() {
      _players.removeAt(index);
      _isSaving = true;
    });

    try {
      await _savePlayers();
    } catch (_) {
      if (mounted) {
        setState(() {
          _players.insert(index, removedName);
        });

        _showMessage(
          isGerman
              ? 'Spieler konnte nicht gelöscht werden.'
              : 'Could not delete player.',
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isSaving = false;
        });
      }
    }
  }

  // Meldung anzeigen
  void _showMessage(String message) {
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: widget.game
            .theme(context)
            .colorScheme
            .surfaceContainerHighest,
      ),
    );
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final game = widget.game;
    final theme = game.theme(context);
    return Theme(
      data: theme,
      child: Scaffold(
        appBar: AppBar(
          title: Text(
            widget.guestsOnly
                ? (isGerman ? 'Gastspieler' : 'Guest players')
                : (isGerman ? 'Spieler verwalten' : 'Manage players'),
          ),
        ),
        body: _isLoading
            ? const Center(child: CircularProgressIndicator())
            : SafeArea(
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(
                      maxWidth: AppLimits.contentMaxWidth,
                    ),
                    child: ListView(
                      padding: const EdgeInsets.all(20),
                      children: [
                        Card(
                          color: theme.colorScheme.surfaceContainer,
                          child: Padding(
                            padding: const EdgeInsets.all(16),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                Text(
                                  widget.guestsOnly
                                      ? (isGerman
                                            ? 'Neuer Gastspieler'
                                            : 'New guest player')
                                      : (isGerman
                                            ? 'Neuer Spieler'
                                            : 'New player'),
                                  style: theme.textTheme.titleMedium?.copyWith(
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                                const SizedBox(height: 12),
                                TextField(
                                  controller: _nameController,
                                  textCapitalization: TextCapitalization.words,
                                  textInputAction: TextInputAction.done,
                                  onSubmitted: (_) => _addPlayer(),
                                  decoration: const InputDecoration(
                                    labelText: 'Name',
                                    border: OutlineInputBorder(),
                                  ),
                                ),
                                const SizedBox(height: 10),
                                FilledButton.icon(
                                  onPressed:
                                      _isSaving ||
                                          _players.length >=
                                              AppLimits.maxPlayers
                                      ? null
                                      : _addPlayer,
                                  icon: const Icon(
                                    Icons.person_add_alt_1_rounded,
                                  ),
                                  label: Text(
                                    isGerman ? 'Hinzufügen' : 'Add player',
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(height: 12),
                        if (!widget.guestsOnly)
                          FilledButton.tonalIcon(
                            onPressed: _isSaving
                                ? null
                                : () => Navigator.of(context).push(
                                    MaterialPageRoute<void>(
                                      builder: (_) => Theme(
                                        data: theme,
                                        child: GroupsScreen(
                                          players: List.of(_players),
                                          isGerman: isGerman,
                                        ),
                                      ),
                                    ),
                                  ),
                            icon: const Icon(Icons.groups_rounded),
                            label: Text(
                              isGerman ? 'Gruppen verwalten' : 'Manage groups',
                            ),
                          ),
                        const SizedBox(height: 18),
                        Text(
                          isGerman
                              ? 'Gespeicherte Spieler '
                                    '(${_players.length}/${AppLimits.maxPlayers})'
                              : 'Saved players '
                                    '(${_players.length}/${AppLimits.maxPlayers})',
                          style: theme.textTheme.titleMedium,
                        ),
                        const SizedBox(height: 8),
                        if (_players.isEmpty)
                          Text(
                            isGerman
                                ? 'Noch keine Spieler gespeichert.'
                                : 'No saved players yet.',
                          ),
                        for (final (index, name) in _players.indexed)
                          Card(
                            color: theme.colorScheme.surfaceContainer,
                            child: ListTile(
                              leading: Icon(
                                Icons.person_rounded,
                                color: game.accent,
                              ),
                              title: Text(name),
                              trailing: IconButton(
                                tooltip: isGerman
                                    ? 'Spieler löschen'
                                    : 'Delete player',
                                onPressed: _isSaving
                                    ? null
                                    : () => _removePlayer(index),
                                icon: const Icon(Icons.delete_outline_rounded),
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
              ),
      ),
    );
  }
}
