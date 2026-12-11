import 'package:flutter/material.dart';

import 'package:prove_it/features/games/shared/domain/game_style.dart';

/// Banner of a game: picture, colour gradient and title.
class GameArt extends StatelessWidget {
  const GameArt({
    super.key,
    required this.game,
    required this.isGerman,
    this.compact = false,
    this.showArrow = false,
  });

  final GameStyle game;
  final bool isGerman;
  final bool compact;
  final bool showArrow;

  @override
  Widget build(BuildContext context) {
    final original = game == GameStyle.bluff;
    return ClipRRect(
      borderRadius: BorderRadius.circular(22),
      child: SizedBox(
        height: compact ? 132 : 220,
        child: Stack(
          fit: StackFit.expand,
          children: [
            if (original)
              ColoredBox(
                color: game.background,
                child: Align(
                  alignment: Alignment.centerRight,
                  child: FractionallySizedBox(
                    widthFactor: 0.73,
                    heightFactor: 1,
                    child: ClipRect(
                      child: FittedBox(
                        fit: BoxFit.cover,
                        child: SizedBox(
                          width: 720,
                          height: 480,
                          child: Stack(
                            children: [
                              Positioned(
                                top: -145,
                                left: -110,
                                width: 941,
                                height: 1672,
                                child: Image.asset(game.asset),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              )
            else
              Image.asset(
                game.asset,
                fit: BoxFit.cover,
                alignment: const Alignment(0.35, 0),
              ),
            DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    game.background,
                    game.background.withValues(alpha: 0.76),
                    Colors.transparent,
                  ],
                  stops: const [0, 0.37, 0.95],
                ),
                border: Border.all(color: game.accent.withValues(alpha: 0.45)),
                borderRadius: BorderRadius.circular(22),
              ),
            ),
            Align(
              alignment: Alignment.centerLeft,
              child: FractionallySizedBox(
                widthFactor: compact ? 0.68 : 0.75,
                child: Padding(
                  padding: EdgeInsets.fromLTRB(compact ? 18 : 22, 12, 6, 12),
                  child: Text(
                    game.title(isGerman).toUpperCase(),
                    maxLines: 3,
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: compact ? 24 : 34,
                      fontWeight: FontWeight.w900,
                      height: 1,
                      shadows: [Shadow(color: game.background, blurRadius: 12)],
                    ),
                  ),
                ),
              ),
            ),
            if (showArrow)
              Positioned(
                bottom: 12,
                right: 12,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: game.background,
                    shape: BoxShape.circle,
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(8),
                    child: Icon(
                      Icons.arrow_forward_rounded,
                      color: game.accent,
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
