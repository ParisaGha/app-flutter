import 'package:flutter/material.dart';

import 'package:prove_it/core/theme/prove_it_colors.dart';

/// Base theme of the app. Each game adds its colours via `GameStyle.theme`.
abstract final class AppTheme {
  static ThemeData get dark => ThemeData(
    useMaterial3: true,
    brightness: Brightness.dark,
    scaffoldBackgroundColor: ProveItColors.appBackground,
    colorScheme: ColorScheme.fromSeed(
      seedColor: ProveItColors.seed,
      brightness: Brightness.dark,
    ),
  );
}
