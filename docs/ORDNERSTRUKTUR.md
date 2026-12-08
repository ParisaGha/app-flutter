# Ordnerstruktur

Das Projekt ist **feature-first** aufgebaut: Code, der zu einer Funktion der App
gehört, liegt in einem gemeinsamen Ordner. Innerhalb eines Features trennen
drei Schichten die Aufgaben (siehe [ARCHITEKTUR.md](ARCHITEKTUR.md)).

## Überblick Repository

```
app-flutter/
├── .github/                    GitHub: CI, PR- und Issue-Vorlagen
│   ├── ISSUE_TEMPLATE/
│   ├── workflows/flutter_ci.yml
│   └── pull_request_template.md
├── android/ ios/ web/          Plattform-Projekte (von Flutter erzeugt)
├── linux/ macos/ windows/
├── assets/                     Bilder und Sounds (in pubspec.yaml eintragen)
├── docs/                       Projektdokumentation (diese Datei)
├── lib/                        Dart-Quellcode der App
├── scripts/                    Hilfsskripte, z. B. Firebase-Smoke-Test
├── test/                       Tests, Ordner spiegeln lib/
├── analysis_options.yaml       Lint-Regeln
├── firebase.json               Firebase-Emulatoren und Deploy
├── firestore.rules             Sicherheitsregeln der Datenbank
├── firestore.indexes.json      Datenbank-Indizes
├── define.firebase.json        Öffentliche Firebase-App-Daten
├── pubspec.yaml                Paketname, Abhängigkeiten, Assets
├── CHANGELOG.md
├── CONTRIBUTING.md
└── README.md
```

## `lib/` im Detail

```
lib/
├── main.dart                       Einstieg: Firebase starten, App anzeigen
│
├── app/                            App-Rahmen
│   ├── prove_it_app.dart           MaterialApp, Sprache (globaler Zustand)
│   └── app_theme.dart              Grund-Theme
│
├── core/                           Feature-übergreifend, kennt keine Features
│   ├── constants/
│   │   ├── app_limits.dart         z. B. maxPlayers = 20
│   │   └── storage_keys.dart       alle SharedPreferences-Schlüssel
│   ├── data/
│   │   └── round_deck.dart         Ziehen ohne Wiederholung
│   ├── theme/
│   │   └── prove_it_colors.dart    Farbpalette
│   ├── utils/
│   │   ├── localized.dart          tr(isGerman, de, en)
│   │   └── round_id.dart           zufällige Runden-IDs
│   └── widgets/
│       └── round_exit_button.dart  „Runde abbrechen“-Knopf
│
└── features/
    ├── account/                    Konto, Freunde, Profil (Firebase)
    │   ├── data/party_account.dart
    │   ├── domain/account_models.dart
    │   └── presentation/
    │       ├── account_gate.dart
    │       ├── friends_screen.dart
    │       └── profile_screen.dart
    │
    ├── games/
    │   ├── shared/                 Gemeinsames aller Spiele
    │   │   ├── domain/game_style.dart
    │   │   └── presentation/
    │   │       ├── game_art.dart
    │   │       ├── game_landing_screen.dart
    │   │       ├── game_start_header.dart
    │   │       └── party_round_layout.dart
    │   ├── bluff/                  „Prove It!“
    │   │   ├── data/question_bank_de.dart, question_bank_en.dart
    │   │   ├── domain/bluff_rules.dart
    │   │   └── presentation/
    │   │       ├── bluff_setup_screen.dart
    │   │       ├── question_screen.dart
    │   │       ├── role_reveal_screen.dart
    │   │       ├── bluff_screen.dart
    │   │       └── widgets/prove_it_widgets.dart
    │   ├── imposter/
    │   │   ├── data/imposter_word_bank.dart
    │   │   ├── domain/imposter_rules.dart
    │   │   └── presentation/imposter_screen.dart
    │   ├── bomb/                   „Wer hat die Bombe?“
    │   │   ├── data/bomb_category_bank.dart
    │   │   └── presentation/bomb_screen.dart
    │   └── content_packs/
    │       └── friends_pack.dart   Kaufpaket „Freunde & Insider“
    │
    ├── home/presentation/home_screen.dart
    │
    ├── monetization/               Käufe und Werbung
    │   ├── data/party_store.dart, party_ads.dart
    │   └── presentation/plus_screen.dart
    │
    ├── players/                    Spieler und Gruppen
    │   ├── data/player_repository.dart, player_groups_repository.dart
    │   └── presentation/
    │       ├── player_screen.dart
    │       ├── groups_screen.dart
    │       ├── group_buttons.dart
    │       └── round_roster_button.dart
    │
    └── settings/
        ├── data/language_repository.dart
        └── presentation/settings_screen.dart
```

## Die drei Schichten eines Features

| Ordner | Inhalt | Darf importieren |
|---|---|---|
| `domain/` | Modelle und Spielregeln, reines Dart | nur `dart:` und andere `domain/` |
| `data/` | Speicher, Firebase, Store, Inhaltslisten | `domain/`, `core/`, `account/data/` |
| `presentation/` | Screens und Widgets | `domain/`, `data/`, `core/`, fremde `presentation/` |

- `core/` importiert nie aus `features/`.
- Ein Feature hat nur die Schichten, die es braucht: `bomb/` hat keine eigenen
  Regeln, also kein `domain/`.
- `account/data/party_account.dart` ist die einzige `data/`-Datei, die andere
  Features importieren dürfen: Sie liefert die Frage „Wer ist angemeldet?“.
- Ausnahme: `games/shared/domain/game_style.dart` nutzt Flutter-Typen
  (`Color`, `IconData`, `ThemeData`), weil Farbe und Icon fest zum Spiel gehören.

## Wohin kommt neuer Code?

| Ich will … | Ablageort |
|---|---|
| ein neues Spiel bauen | `features/games/<spiel>/` mit `data/`, `domain/`, `presentation/`; Eintrag in `GameStyle` |
| neue Fragen oder Wörter | `features/games/<spiel>/data/…_bank.dart` |
| eine Spielregel ändern | `features/games/<spiel>/domain/…_rules.dart` + Test |
| einen neuen Screen | `features/<feature>/presentation/<name>_screen.dart` |
| ein Widget, das nur ein Screen nutzt | als private Klasse (`_Name`) in dieselbe Datei |
| ein Widget für mehrere Screens eines Features | `features/<feature>/presentation/widgets/` |
| ein Widget für mehrere Features | `core/widgets/` |
| einen neuen Speicherschlüssel | `core/constants/storage_keys.dart` |
| eine neue Farbe | `core/theme/prove_it_colors.dart` |
| ein neues Bild oder einen Sound | `assets/` und in `pubspec.yaml` eintragen |

## Dateinamen

- `snake_case.dart`, eine öffentliche Hauptklasse pro Datei.
- Endungen zeigen die Rolle: `_screen.dart`, `_repository.dart`, `_rules.dart`,
  `_bank.dart`, `_models.dart`.
- Testdatei = Quelldatei + `_test.dart` im gespiegelten Pfad unter `test/`:
  `lib/features/games/bluff/domain/bluff_rules.dart` →
  `test/features/games/bluff/domain/bluff_rules_test.dart`.
