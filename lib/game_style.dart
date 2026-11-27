import 'package:flutter/material.dart';

enum GameStyle {
  bluff(
    'Prove It!',
    'Prove It!',
    'Wer sagt die Wahrheit?',
    'Who is telling the truth?',
    'assets/prove_it_background.png',
    Color(0xFFC49AFF),
    Color(0xFF171124),
    Icons.record_voice_over_rounded,
  ),
  imposter(
    'Imposter',
    'Imposter',
    'Finde den Imposter, bevor es zu spät ist.',
    'Find the imposter before it is too late.',
    'assets/imposter.png',
    Color(0xFF62E8DB),
    Color(0xFF091C20),
    Icons.visibility_off_rounded,
  ),
  bomb(
    'Wer hat die Bombe?',
    'Who has the bomb?',
    'Antwort geben. Handy weiter. Die Zeit läuft.',
    'Give an answer. Pass the phone. Time is ticking.',
    'assets/bomb.png',
    Color(0xFFFFAD6F),
    Color(0xFF25150F),
    Icons.timer_rounded,
  );

  const GameStyle(
    this.de,
    this.en,
    this.descriptionDe,
    this.descriptionEn,
    this.asset,
    this.accent,
    this.background,
    this.icon,
  );

  final String de;
  final String en;
  final String descriptionDe;
  final String descriptionEn;
  final String asset;
  final Color accent;
  final Color background;
  final IconData icon;

  int get minimum => this == bomb ? 2 : 3;

  String title(bool german) => german ? de : en;
  String subtitle(bool german) => german ? descriptionDe : descriptionEn;

  ThemeData theme(BuildContext context) {
    final base = Theme.of(context);
    return base.copyWith(
      scaffoldBackgroundColor: background,
      colorScheme: ColorScheme.fromSeed(
        seedColor: accent,
        brightness: Brightness.dark,
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: background,
        foregroundColor: Colors.white,
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size(0, 50),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          textStyle: const TextStyle(fontSize: 15, fontWeight: FontWeight.w800),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size(0, 46),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
        ),
      ),
    );
  }
}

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
