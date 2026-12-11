import 'package:flutter/material.dart';

/// Colour palette of the app shell and the purple "Prove It!" game screens.
///
/// Before the refactoring these values were copied into every bluff screen.
/// Use the named constants instead of new hex literals.
abstract final class ProveItColors {
  // App shell
  static const appBackground = Color(0xFF171124);
  static const seed = Color(0xFFB388FF);
  static const settingsCard = Color(0xFF30213F);
  static const settingsMuted = Color(0xFFBDB1CE);

  // Prove It! round screens
  static const background = Color(0xFF130D21);
  static const card = Color(0xFF281A3E);
  static const cardBorder = Color(0xFF493267);
  static const accent = Color(0xFFB585F9);
  static const lightPurple = Color(0xFFE5D1FF);
  static const muted = Color(0xFFBBA9D0);
  static const onAccent = Color(0xFF1D0D30);
  static const badge = Color(0xFF392250);
  static const badgeBorder = Color(0xFF6A468D);
  static const avatar = Color(0xFF603E83);
  static const highlight = Color(0xFF3C2459);
  static const chip = Color(0xFF4A3268);
  static const divider = Color(0xFF5B4078);
  static const dialogBorder = Color(0xFF67438E);
  static const danger = Color(0xFFEF9BB6);
  static const snackBar = Color(0xFF50316F);
  static const progressTrack = Color(0xFF38234F);
  static const sliderTrack = Color(0xFF60477D);
  static const inputFill = Color(0xFF1A102B);
  static const inputBorder = Color(0xFF695087);
  static const inputHint = Color(0xFF9985B0);
}
