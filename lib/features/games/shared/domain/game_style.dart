import 'package:flutter/material.dart';

/// The three party games with their texts, colours and rules.
///
/// Enhanced enum: every value carries its own data, so a new game needs only
/// one new entry here plus its screens.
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

  /// Minimum number of players needed to start a round.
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
