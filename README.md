# PROVE IT!

Partyspiele für eine Gruppe und ein Handy. Projekt im Modul
*App-Entwicklung mit Flutter*, HS Flensburg, WiSe 2026/27.

| Spiel | Idee | Spieler |
|---|---|---|
| **Prove It!** | Alle beantworten dieselbe Frage. Eine Antwort wird gezeigt, alle behaupten, sie stamme von ihnen. Die Judges finden heraus, wer die Wahrheit sagt. | ab 3 |
| **Imposter** | Alle sehen ein geheimes Wort, nur der Imposter nicht. Reihum Hinweise geben, dann abstimmen. | ab 3 |
| **Wer hat die Bombe?** | Kategorie nennen, Handy weitergeben. Wer es hält, wenn der versteckte Timer abläuft, verliert. | ab 2 |

Optional: Konten, Freunde und Statistik über Firebase; *Prove It Plus*,
Werbefreiheit und das Paket „Freunde & Insider“ über RevenueCat; Werbung über
AdMob.

## Schnellstart

Voraussetzungen: Flutter 3.47 (stable), Dart 3.13.

```bash
flutter pub get
flutter run -d emulator-5554      # Android mit Firebase
flutter run --dart-define=PROVE_IT_OFFLINE=true  # lokal ohne Konto
flutter test
```

Mit Firebase, Emulatoren, Käufen und Testwerbung:
[docs/SETUP_FIREBASE_UND_PLUS.md](docs/SETUP_FIREBASE_UND_PLUS.md).

## Dokumentation

| Dokument | Inhalt |
|---|---|
| [docs/ARCHITEKTUR.md](docs/ARCHITEKTUR.md) | Schichten, Entwurfsmuster, Datenfluss |
| [docs/ORDNERSTRUKTUR.md](docs/ORDNERSTRUKTUR.md) | Ordner und wohin neuer Code gehört |
| [docs/CODE_STANDARDS.md](docs/CODE_STANDARDS.md) | Benennung, Stil, Tests, Kommentare |
| [docs/GITHUB_WORKFLOW.md](docs/GITHUB_WORKFLOW.md) | Branches, Commits, Pull Requests, Releases |
| [docs/SETUP_FIREBASE_UND_PLUS.md](docs/SETUP_FIREBASE_UND_PLUS.md) | Firebase, Emulatoren, Käufe, Werbung |
| [CONTRIBUTING.md](CONTRIBUTING.md) | Kurzanleitung zum Mitarbeiten |
| [CHANGELOG.md](CHANGELOG.md) | Änderungen pro Version |

## Projektaufbau in einem Satz

`lib/features/<feature>/` mit den Schichten `data/` (Speicher, Dienste),
`domain/` (Regeln, Modelle) und `presentation/` (Screens); Gemeinsames liegt in
`lib/core/`, der App-Rahmen in `lib/app/`.

## Termine

| Datum | Leistung |
|---|---|
| 17.12.2026 | Abschlusspräsentation |
| 07.01.2027 | Abgabe des dokumentierten Codes |
