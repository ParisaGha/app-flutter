import 'package:flutter/material.dart';

import 'package:prove_it/core/constants/app_limits.dart';
import 'package:prove_it/features/account/data/party_account.dart';
import 'package:prove_it/features/games/bluff/presentation/bluff_setup_screen.dart';
import 'package:prove_it/features/games/bomb/presentation/bomb_screen.dart';
import 'package:prove_it/features/games/imposter/domain/imposter_rules.dart';
import 'package:prove_it/features/games/imposter/presentation/imposter_screen.dart';
import 'package:prove_it/features/games/shared/domain/game_style.dart';
import 'package:prove_it/features/games/shared/presentation/game_start_header.dart';
import 'package:prove_it/features/players/presentation/round_roster_button.dart';

/// Entry point of a game (Factory): picks the matching setup screen.
///
/// "Prove It!" has its own setup with judges. Imposter and bomb share
/// [_PartySetupScreen].
class GameLandingScreen extends StatelessWidget {
  const GameLandingScreen({
    super.key,
    required this.game,
    required this.isGerman,
  });

  final GameStyle game;
  final bool isGerman;

  @override
  Widget build(BuildContext context) => game == GameStyle.bluff
      ? Theme(
          data: game.theme(context),
          child: BluffSetupScreen(isGerman: isGerman),
        )
      : _PartySetupScreen(game: game, isGerman: isGerman);
}

class _PartySetupScreen extends StatefulWidget {
  const _PartySetupScreen({required this.game, required this.isGerman});

  final GameStyle game;
  final bool isGerman;

  @override
  State<_PartySetupScreen> createState() => _PartySetupScreenState();
}

class _PartySetupScreenState extends State<_PartySetupScreen> {
  Set<String> _selected = {};
  bool _loading = true;
  bool _loadFailed = false;
  bool _showHint = false;
  int _imposterCount = 1;

  int get _maxImposters => ImposterRules.maxImposters(_selected.length);

  bool get _isGerman => widget.isGerman;

  @override
  void initState() {
    super.initState();
    _loadPlayers();
  }

  Future<void> _loadPlayers() async {
    try {
      final saved = await PartyAccount.playerNames();
      final players = saved.take(AppLimits.maxPlayers).toSet();
      if (!mounted) return;
      setState(() {
        _selected = PartyAccount.client == null
            ? players
            : players.take(1).toSet();
        _loading = false;
        _loadFailed = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _loadFailed = true;
      });
    }
  }

  void _start() {
    final players = _selected.toList();
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => widget.game == GameStyle.imposter
            ? ImposterScreen(
                players: players,
                isGerman: _isGerman,
                showHint: _showHint,
                imposterCount: _imposterCount,
              )
            : BombScreen(players: players, isGerman: _isGerman),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final minimum = widget.game.minimum;
    return Theme(
      data: widget.game.theme(context),
      child: Scaffold(
        appBar: AppBar(title: Text(widget.game.title(_isGerman))),
        body: SafeArea(
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              GameStartHeader(
                game: widget.game,
                isGerman: _isGerman,
                onStart:
                    !_loading && !_loadFailed && _selected.length >= minimum
                    ? _start
                    : null,
              ),
              if (_loading)
                const Center(child: CircularProgressIndicator())
              else if (_loadFailed)
                OutlinedButton(
                  onPressed: () {
                    setState(() => _loading = true);
                    _loadPlayers();
                  },
                  child: Text(
                    _isGerman
                        ? 'Laden fehlgeschlagen. Erneut versuchen'
                        : 'Could not load players. Try again',
                  ),
                )
              else
                RoundRosterButton(
                  game: widget.game,
                  isGerman: _isGerman,
                  selected: _selected,
                  onChanged: (names) => setState(() {
                    _selected = names;
                    _imposterCount = _imposterCount.clamp(1, _maxImposters);
                  }),
                ),
              if (!_loading &&
                  !_loadFailed &&
                  widget.game == GameStyle.imposter) ...[
                const SizedBox(height: 14),
                Card(
                  child: Column(
                    children: [
                      SwitchListTile(
                        title: Text(
                          _isGerman
                              ? 'Hinweis für Imposter'
                              : 'Hint for imposters',
                        ),
                        value: _showHint,
                        onChanged: (enabled) =>
                            setState(() => _showHint = enabled),
                      ),
                      ListTile(
                        title: Text(
                          _isGerman
                              ? 'Anzahl der Imposter'
                              : 'Number of imposters',
                        ),
                        trailing: DropdownButton<int>(
                          value: _imposterCount,
                          onChanged: _maxImposters == 1
                              ? null
                              : (count) {
                                  if (count != null) {
                                    setState(() => _imposterCount = count);
                                  }
                                },
                          items: [
                            for (var count = 1; count <= _maxImposters; count++)
                              DropdownMenuItem(
                                value: count,
                                child: Text('$count'),
                              ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
