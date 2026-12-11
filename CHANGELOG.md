# Changelog

Format nach [Keep a Changelog](https://keepachangelog.com/de/1.1.0/),
Versionen nach [SemVer](https://semver.org/lang/de/).

## [Unveröffentlicht]

### Geändert

- `lib/` feature-first aufgeteilt: `app/`, `core/`, `features/<feature>/`
  mit `data/`, `domain/`, `presentation/`.
- Paketname `flutter_application_1` → `prove_it`; Imports nur noch
  `package:prove_it/...`.
- Sprache wird nur noch in `ProveItApp` geladen und als `isGerman` an alle
  Screens gegeben (vorher in sieben Dateien einzeln gelesen).
- `GameSetupScreen` heißt jetzt `BluffSetupScreen`.
- `PLUS_SETUP.md` nach `docs/SETUP_FIREBASE_UND_PLUS.md` verschoben.

### Hinzugefügt

- Repositories: `LanguageRepository`, `PlayerRepository`,
  `PlayerGroupsRepository`.
- Spielregeln als reines Dart: `BluffRules`, `ImposterRules` mit Unit-Tests.
- Gemeinsame Widgets für die Prove-It!-Screens (`ProveItCard`,
  `ProveItPrimaryButton`, `ProveItRoundScaffold`, …) statt dreifach kopiertem
  Code.
- `StorageKeys`, `AppLimits`, `ProveItColors` statt verstreuter Literale.
- Strengere Lint-Regeln in `analysis_options.yaml`.
- Dokumentation in `docs/`, `CONTRIBUTING.md`, GitHub-CI, PR- und
  Issue-Vorlagen.

## [1.0.0+1]

- Erste Version mit drei Spielen, Firebase-Konten, Plus und Werbung.
