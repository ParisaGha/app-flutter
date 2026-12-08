import 'package:flutter/material.dart';

import 'package:prove_it/features/games/shared/domain/game_style.dart';
import 'package:prove_it/features/games/shared/presentation/game_art.dart';

/// Shared introduction and start action above the player selection.
class GameStartHeader extends StatelessWidget {
  const GameStartHeader({
    super.key,
    required this.game,
    required this.isGerman,
    required this.onStart,
  });

  final GameStyle game;
  final bool isGerman;
  final VoidCallback? onStart;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        GameArt(game: game, isGerman: isGerman),
        const SizedBox(height: 16),
        Text(
          game.subtitle(isGerman),
          style: Theme.of(context).textTheme.titleMedium,
        ),
        const SizedBox(height: 12),
        FilledButton.icon(
          icon: const Icon(Icons.play_arrow_rounded),
          label: Text(isGerman ? 'Spiel starten' : 'Start game'),
          onPressed: onStart,
          style: FilledButton.styleFrom(
            minimumSize: const Size(0, 50),
            foregroundColor: game.background,
            backgroundColor: game.accent,
          ),
        ),
        const SizedBox(height: 12),
      ],
    );
  }
}
