import 'package:flutter/material.dart';

import 'package:prove_it/core/theme/prove_it_colors.dart';
import 'package:prove_it/core/widgets/round_exit_button.dart';

/// Purple card with a rounded border, used on every Prove It! round screen.
class ProveItCard extends StatelessWidget {
  const ProveItCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(20),
  });

  final Widget child;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: padding,
      decoration: BoxDecoration(
        color: ProveItColors.card,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: ProveItColors.cardBorder),
      ),
      child: child,
    );
  }
}

/// Highlighted card for the answer or the real one.
class ProveItHighlightCard extends StatelessWidget {
  const ProveItHighlightCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(24),
  });

  final Widget child;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: padding,
      decoration: BoxDecoration(
        color: ProveItColors.highlight,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: ProveItColors.accent, width: 1.5),
      ),
      child: child,
    );
  }
}

/// Large pill-shaped main action of a round screen.
class ProveItPrimaryButton extends StatelessWidget {
  const ProveItPrimaryButton({
    super.key,
    required this.label,
    required this.icon,
    required this.onPressed,
  });

  final String label;
  final IconData icon;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 60,
      child: FilledButton(
        onPressed: onPressed,
        style: FilledButton.styleFrom(
          backgroundColor: ProveItColors.accent,
          foregroundColor: ProveItColors.onAccent,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(35),
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 25),
            const SizedBox(width: 10),
            Flexible(
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  label,
                  textAlign: TextAlign.center,
                  maxLines: 1,
                  style: const TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 0.5,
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

/// Outlined pill-shaped secondary action.
class ProveItSecondaryButton extends StatelessWidget {
  const ProveItSecondaryButton({
    super.key,
    required this.label,
    required this.icon,
    required this.onPressed,
  });

  final String label;
  final IconData icon;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 56,
      child: OutlinedButton.icon(
        onPressed: onPressed,
        icon: Icon(icon),
        label: Text(label),
        style: OutlinedButton.styleFrom(
          foregroundColor: ProveItColors.lightPurple,
          side: const BorderSide(color: ProveItColors.accent),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(35),
          ),
        ),
      ),
    );
  }
}

/// Round icon badge at the top of a round screen.
class ProveItIconBadge extends StatelessWidget {
  const ProveItIconBadge({
    super.key,
    required this.icon,
    this.size = 115,
    this.iconSize = 65,
    this.iconColor = ProveItColors.lightPurple,
    this.bordered = true,
  });

  final IconData icon;
  final double size;
  final double iconSize;
  final Color iconColor;
  final bool bordered;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: ProveItColors.badge,
        shape: BoxShape.circle,
        border: bordered
            ? Border.all(color: ProveItColors.badgeBorder, width: 2)
            : null,
      ),
      child: Icon(icon, size: iconSize, color: iconColor),
    );
  }
}

/// Scaffold of a running Prove It! round.
///
/// Blocks the system back gesture and offers [RoundExitButton] instead, so a
/// round is never left by accident.
class ProveItRoundScaffold extends StatelessWidget {
  const ProveItRoundScaffold({
    super.key,
    required this.isGerman,
    required this.body,
    this.resizeToAvoidBottomInset,
  });

  final bool isGerman;
  final Widget body;
  final bool? resizeToAvoidBottomInset;

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      child: Scaffold(
        backgroundColor: ProveItColors.background,
        resizeToAvoidBottomInset: resizeToAvoidBottomInset,
        appBar: AppBar(
          backgroundColor: ProveItColors.background,
          automaticallyImplyLeading: false,
          centerTitle: true,
          title: const Text(
            'PROVE IT!',
            style: TextStyle(fontWeight: FontWeight.w900, letterSpacing: 1.2),
          ),
          actions: [RoundExitButton(isGerman: isGerman)],
        ),
        body: SafeArea(child: body),
      ),
    );
  }
}
