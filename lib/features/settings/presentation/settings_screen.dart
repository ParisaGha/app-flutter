import 'package:flutter/material.dart';

import 'package:prove_it/core/theme/prove_it_colors.dart';
import 'package:prove_it/features/monetization/data/party_ads.dart';
import 'package:prove_it/features/settings/data/language_repository.dart';

/// Language selection. The choice is saved by the app root.
class SettingsScreen extends StatelessWidget {
  final String language;
  final ValueChanged<String> onLanguageChanged;

  const SettingsScreen({
    super.key,
    required this.language,
    required this.onLanguageChanged,
  });

  @override
  Widget build(BuildContext context) {
    final isGerman = language == LanguageRepository.german;

    return Scaffold(
      backgroundColor: ProveItColors.appBackground,
      appBar: AppBar(
        title: Text(isGerman ? 'Einstellungen' : 'Settings'),
        backgroundColor: ProveItColors.appBackground,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 20),

            Text(
              isGerman ? 'Sprache auswählen' : 'Choose language',
              style: const TextStyle(fontSize: 26, fontWeight: FontWeight.bold),
            ),

            const SizedBox(height: 10),

            Text(
              isGerman
                  ? 'In welcher Sprache möchtest du spielen?'
                  : 'Which language would you like to play in?',
              style: const TextStyle(color: ProveItColors.settingsMuted),
            ),

            const SizedBox(height: 30),

            // Moderne Flutter-Sprachauswahl
            RadioGroup<String>(
              groupValue: language,
              onChanged: (value) {
                if (value != null) {
                  onLanguageChanged(value);
                }
              },
              child: const Card(
                color: ProveItColors.settingsCard,
                child: Column(
                  children: [
                    RadioListTile<String>(
                      title: Text('🇩🇪 Deutsch'),
                      value: LanguageRepository.german,
                      activeColor: ProveItColors.seed,
                    ),

                    Divider(height: 1),

                    RadioListTile<String>(
                      title: Text('🇬🇧 English'),
                      value: LanguageRepository.english,
                      activeColor: ProveItColors.seed,
                    ),
                  ],
                ),
              ),
            ),

            if (PartyAds.testPreviewEnabled) ...[
              const SizedBox(height: 22),
              FilledButton.icon(
                icon: const Icon(Icons.ondemand_video_outlined),
                label: Text(isGerman ? 'Testwerbung anzeigen' : 'Show test ad'),
                onPressed: () async {
                  final shown = await PartyAds.showTestPreview();
                  if (!context.mounted || shown) return;
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        isGerman
                            ? 'Testanzeige gerade nicht verfügbar.'
                            : 'Test ad is currently unavailable.',
                      ),
                    ),
                  );
                },
              ),
            ],
            const SizedBox(height: 22),

            Row(
              children: [
                const Icon(Icons.save_outlined, color: ProveItColors.seed),

                const SizedBox(width: 10),

                Expanded(
                  child: Text(
                    isGerman
                        ? 'Deine Auswahl wird automatisch gespeichert.'
                        : 'Your choice is saved automatically.',
                    style: const TextStyle(
                      fontSize: 13,
                      color: ProveItColors.settingsMuted,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
