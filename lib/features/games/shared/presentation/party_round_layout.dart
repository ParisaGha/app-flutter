import 'package:flutter/material.dart';

import 'package:prove_it/core/constants/app_limits.dart';
import 'package:prove_it/features/games/shared/domain/game_style.dart';
import 'package:prove_it/features/games/shared/presentation/game_art.dart';

/// Shared layout of the imposter and bomb rounds (Template pattern):
/// banner, a card with icon, heading and text, then the [actions].
class PartyRoundLayout extends StatelessWidget {
  const PartyRoundLayout({
    super.key,
    required this.game,
    required this.isGerman,
    required this.icon,
    this.headerIcon,
    required this.heading,
    required this.description,
    required this.actions,
  });

  final GameStyle game;
  final bool isGerman;
  final IconData icon;
  final Widget? headerIcon;
  final String heading;
  final String description;
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) {
    final theme = game.theme(context);
    return Theme(
      data: theme,
      child: Scaffold(
        appBar: AppBar(title: Text(game.title(isGerman))),
        body: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(
                maxWidth: AppLimits.contentMaxWidth,
              ),
              child: ListView(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
                children: [
                  GameArt(game: game, isGerman: isGerman, compact: true),
                  const SizedBox(height: 20),
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: Color.alphaBlend(
                        game.accent.withValues(alpha: 0.08),
                        game.background,
                      ),
                      border: Border.all(
                        color: game.accent.withValues(alpha: 0.28),
                      ),
                      borderRadius: BorderRadius.circular(22),
                    ),
                    child: Column(
                      children: [
                        headerIcon ?? Icon(icon, size: 30, color: game.accent),
                        const SizedBox(height: 8),
                        Text(
                          heading,
                          textAlign: TextAlign.center,
                          style: theme.textTheme.headlineSmall?.copyWith(
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          description,
                          textAlign: TextAlign.center,
                          style: theme.textTheme.bodyLarge,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  for (final action in actions)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: action,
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

/// Loading or error state while a round draws its prompt.
class RoundPromptStatus extends StatelessWidget {
  const RoundPromptStatus({
    super.key,
    required this.game,
    required this.isGerman,
    required this.loading,
    required this.onRetry,
  });

  final GameStyle game;
  final bool isGerman;
  final bool loading;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return PartyRoundLayout(
      game: game,
      isGerman: isGerman,
      icon: loading ? game.icon : Icons.error_outline_rounded,
      heading: loading
          ? (isGerman ? 'Runde wird geladen' : 'Loading round')
          : (isGerman
                ? 'Runde konnte nicht geladen werden'
                : 'Could not load the round'),
      description: '',
      actions: [
        if (loading)
          const Center(child: CircularProgressIndicator())
        else
          FilledButton(
            onPressed: onRetry,
            child: Text(isGerman ? 'Erneut versuchen' : 'Try again'),
          ),
      ],
    );
  }
}
