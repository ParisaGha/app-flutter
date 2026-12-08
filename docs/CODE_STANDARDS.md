# Code-Standards

Grundlage ist [Effective Dart](https://dart.dev/effective-dart) und der
[Flutter Style Guide](https://github.com/flutter/flutter/blob/main/docs/contributing/Style-guide-for-Flutter-repo.md).
Die meisten Regeln prüft `flutter analyze` automatisch über
`analysis_options.yaml`. Hier steht, was das Werkzeug nicht prüfen kann, und
warum die Regeln gelten.

## Werkzeuge

| Befehl | Zweck | Wann |
|---|---|---|
| `dart format lib test` | einheitliche Formatierung | vor jedem Commit |
| `flutter analyze` | Lint-Regeln, Typfehler | vor jedem Commit, in CI |
| `flutter test` | Unit- und Widget-Tests | vor jedem Commit, in CI |
| `dart fix --apply` | automatische Lint-Korrekturen | nach Regeländerungen |

`flutter analyze` muss **0 Meldungen** zeigen. `// ignore:` nur mit Begründung
im selben Kommentar.

## Benennung

| Was | Stil | Beispiel |
|---|---|---|
| Dateien, Ordner | `snake_case` | `bluff_setup_screen.dart` |
| Klassen, Enums, Typedefs | `UpperCamelCase` | `BluffRules`, `ImposterPhase` |
| Variablen, Methoden, Parameter | `lowerCamelCase` | `judgeCount`, `drawRoles()` |
| Konstanten | `lowerCamelCase` | `maxPlayers` (nicht `MAX_PLAYERS`) |
| private Member | führender `_` | `_remainingPlayers` |
| bool | Frage-Form | `isGerman`, `hasPlus`, `canStart` |

- Bezeichner sind **englisch**. Texte für Nutzer sind deutsch **und** englisch.
- Screens enden auf `Screen`, Repositories auf `Repository`, Regeln auf `Rules`.
- Keine Abkürzungen außer gängigen (`id`, `url`). `count` statt `cnt`.

## Imports

```dart
import 'dart:math';                                   // 1. dart:

import 'package:flutter/material.dart';               // 2. Pakete, alphabetisch
import 'package:prove_it/core/theme/prove_it_colors.dart';
import 'package:shared_preferences/shared_preferences.dart';
```

- Immer `package:prove_it/...`, nie relative Pfade (`always_use_package_imports`).
- Reihenfolge prüft `directives_ordering`; `dart fix --apply` sortiert.

## Dateien und Klassen

- Eine öffentliche Hauptklasse pro Datei. Kleine Hilfswidgets, die nur diese
  Datei braucht, als private Klasse (`_JudgeCard`) in dieselbe Datei.
- Richtwert: unter 400 Zeilen pro Datei, unter 60 Zeilen pro `build`-Methode.
  Wird es länger, Teile in private Widgets auslagern.
- Wo welche Datei hingehört: [ORDNERSTRUKTUR.md](ORDNERSTRUKTUR.md).

## Widgets

- `const`-Konstruktoren, wo möglich (`prefer_const_constructors`).
- Teile des UI als **eigene Widget-Klasse**, nicht als `Widget _buildX()`-Methode,
  wenn sie eigenen Zustand haben oder an mehreren Stellen vorkommen.
- `StatelessWidget`, solange kein Zustand nötig ist.
- Nach jedem `await` in einem `State` erst `if (!mounted) return;` prüfen
  (`use_build_context_synchronously`).
- Controller (`TextEditingController`, `Timer`, `AudioPlayer`) in `dispose()`
  freigeben.

## Logik und Daten

- **Spielregeln gehören in `domain/`**, nicht in Widgets. Sie sind reines Dart
  und haben Unit-Tests. Beispiel: `BluffRules.maxJudges()`.
- **Speicherzugriff nur über Repositories** in `data/`. Screens kennen keine
  `SharedPreferences`-Schlüssel. Neue Schlüssel in `StorageKeys`.
- **Keine Magic Numbers.** Grenzen in `AppLimits` oder in der Rules-Klasse,
  Farben in `ProveItColors`.
- Fehler beim Laden zeigen einen „Erneut versuchen“-Knopf, nie einen leeren
  Screen.

## Mehrsprachigkeit

- Sprache kommt als `bool isGerman` von `ProveItApp` und wird weitergereicht.
  Kein Screen liest die Sprache selbst aus dem Speicher.
- Texte mit `tr(isGerman, 'Deutsch', 'English')` aus `core/utils/localized.dart`
  oder einem lokalen `_t(de, en)`.
- Jeder sichtbare Text existiert in beiden Sprachen, auch Tooltips und
  Fehlermeldungen.

## Kommentare und Dokumentation

- Öffentliche Klassen und nicht offensichtliche Methoden bekommen einen
  `///`-Doc-Kommentar: **was** und **warum**, nicht **wie**.
- Erster Satz ist eine Zusammenfassung und endet mit Punkt.
- Doc-Kommentare auf Englisch, Projekt-Dokumentation in `docs/` auf Deutsch.
  Ältere deutsche Inline-Kommentare (`// Judges auslosen.`) bleiben stehen.
- Kein auskommentierter Code. Dafür gibt es Git.
- `TODO(name): …` nur mit Namen und am besten mit Issue-Nummer.

```dart
/// Highest allowed judge count: at least two players must stay non-judges.
static int maxJudges(int playerCount) { … }
```

## Tests

- Testordner spiegelt `lib/`: `lib/a/b.dart` → `test/a/b_test.dart`.
- Jede Rules-Klasse hat Unit-Tests für Normalfall und Grenzen.
- Widget-Tests für vollständige Spielabläufe (`test/party_games_test.dart`).
- Speicher in Tests mit `InMemorySharedPreferencesAsync` ersetzen, nie echte
  Daten.
- Testnamen beschreiben Verhalten: `'keeps at least two non-judges'`.

## Sicherheit

- Keine Passwörter, Servicekonten oder privaten Schlüssel im Code oder im Repo.
- Konfiguration über `--dart-define` bzw. `define.local.json` (von Git ignoriert).
- Rechte prüft `firestore.rules`, nicht die App. Jede neue Sammlung braucht
  eine Regel.
