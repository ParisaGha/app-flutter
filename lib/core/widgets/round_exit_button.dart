import 'package:flutter/material.dart';

import 'package:prove_it/core/theme/prove_it_colors.dart';
import 'package:prove_it/core/utils/localized.dart';

/// Close button in the app bar of a running round.
///
/// Asks for confirmation and then returns to the home screen.
class RoundExitButton extends StatefulWidget {
  const RoundExitButton({super.key, required this.isGerman});

  final bool isGerman;

  @override
  State<RoundExitButton> createState() => _RoundExitButtonState();
}

class _RoundExitButtonState extends State<RoundExitButton> {
  bool _dialogOpen = false;

  String _t(String de, String en) => tr(widget.isGerman, de, en);

  Future<void> _confirmExit() async {
    if (_dialogOpen) return;

    _dialogOpen = true;

    final shouldExit = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: ProveItColors.card,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(22),
            side: const BorderSide(color: ProveItColors.dialogBorder),
          ),
          title: Row(
            children: [
              const Icon(
                Icons.warning_amber_rounded,
                color: ProveItColors.accent,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  _t('Runde abbrechen?', 'Quit round?'),
                  style: const TextStyle(
                    color: ProveItColors.lightPurple,
                    fontWeight: FontWeight.bold,
                    fontSize: 21,
                  ),
                ),
              ),
            ],
          ),
          content: Text(
            _t(
              'Wenn du die Runde abbrichst, '
                  'gehen alle aktuellen Antworten '
                  'und der Spielfortschritt verloren.\n\n'
                  'Möchtest du die Runde wirklich beenden?',
              'If you quit this round, '
                  'all current answers and progress '
                  'will be lost.\n\n'
                  'Are you sure you want to quit?',
            ),
            style: const TextStyle(color: Colors.white, height: 1.5),
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext, false);
              },
              child: Text(
                _t('WEITERSPIELEN', 'KEEP PLAYING'),
                style: const TextStyle(
                  color: ProveItColors.lightPurple,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: ProveItColors.accent,
                foregroundColor: ProveItColors.onAccent,
              ),
              onPressed: () {
                Navigator.pop(dialogContext, true);
              },
              child: Text(
                _t('RUNDE BEENDEN', 'QUIT ROUND'),
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
            ),
          ],
        );
      },
    );

    if (!mounted) return;

    _dialogOpen = false;

    if (shouldExit == true) {
      // Alle Spielbildschirme schließen.
      // Zur vorhandenen Startseite zurückkehren.
      Navigator.of(context).popUntil((route) => route.isFirst);
    }
  }

  @override
  Widget build(BuildContext context) {
    return IconButton(
      tooltip: _t('Runde abbrechen', 'Quit round'),
      icon: const Icon(
        Icons.close_rounded,
        color: ProveItColors.lightPurple,
        size: 27,
      ),
      onPressed: _confirmExit,
    );
  }
}
