# Architektur

PROVE IT! ist eine Partyspiele-App mit drei Spielen auf einem Handy:
**Prove It!** (Bluff), **Imposter** und **Wer hat die Bombe?**. Optional gibt es
Konten, Freunde und Statistiken über Firebase sowie Käufe und Werbung.

## Schichten

```mermaid
flowchart TD
    subgraph presentation["presentation/ (Widgets)"]
        Screens["Screens<br/>HomeScreen, BluffScreen, …"]
    end
    subgraph domain["domain/ (reines Dart)"]
        Rules["Regeln<br/>BluffRules, ImposterRules"]
        Models["Modelle<br/>GameStyle, RoundResult, …"]
    end
    subgraph data["data/ (Speicher und Dienste)"]
        Repos["Repositories<br/>Language, Player, PlayerGroups"]
        Facades["Fassaden<br/>PartyAccount, PartyStore, PartyAds"]
        Banks["Inhalte<br/>Fragen, Wörter, Kategorien"]
    end
    subgraph external["Extern"]
        Prefs[("SharedPreferences")]
        Firebase[("Firebase Auth + Firestore")]
        RC[("RevenueCat")]
        Ads[("Google Mobile Ads")]
    end

    Screens --> Rules
    Screens --> Models
    Screens --> Repos
    Screens --> Facades
    Screens --> Banks
    Repos --> Prefs
    Facades --> Firebase
    Facades --> RC
    Facades --> Ads
```

| Schicht | Aufgabe | Beispiel |
|---|---|---|
| **presentation** | Anzeigen und Eingaben, kein Speicherzugriff | `bluff_screen.dart` |
| **domain** | Spielregeln und Datenklassen, ohne Flutter testbar | `bluff_rules.dart` |
| **data** | Laden und Speichern, Kommunikation mit Diensten | `player_repository.dart` |

Die Ordner dazu beschreibt [ORDNERSTRUKTUR.md](ORDNERSTRUKTUR.md).

## Eingesetzte Entwurfsmuster

| Muster | Wo | Warum |
|---|---|---|
| **Repository** | `LanguageRepository`, `PlayerRepository`, `PlayerGroupsRepository` | Screens kennen keine Speicherschlüssel. Speicher lässt sich im Test austauschen. |
| **Facade** | `PartyAccount`, `PartyStore`, `PartyAds` | Eine schmale API vor Firebase, RevenueCat und AdMob. Screens erzeugen keine SDK-Instanzen. Ausnahme: `AccountGate` meldet über `PartyAccount.auth` direkt an; `PlusScreen` nutzt den Typ `Package`. |
| **Singleton** (statisch) | dieselben drei Fassaden | Pro App gibt es genau eine Firebase-, Store- und Werbe-Verbindung. |
| **Observer** | `PartyStore.access`, `PartyAds.privacyRequired` (`ValueNotifier`) | Widgets bauen sich neu, sobald ein Kauf freigeschaltet wird. |
| **State** | `ImposterPhase` + `switch` in `ImposterScreen` | Jede Phase (Übergabe, Rolle, Diskussion, Abstimmung, Ergebnis) hat eigenen Text und eigene Knöpfe. |
| **Factory** | `GameLandingScreen` | Wählt zum `GameStyle` den passenden Setup-Screen. |
| **Template** (Layout) | `PartyRoundLayout`, `ProveItRoundScaffold` | Gleiches Gerüst, nur Inhalt wechselt. |
| **Enhanced Enum** | `GameStyle` | Titel, Farben, Bild und Mindestspielerzahl hängen am Spiel selbst. |
| **Lifting State Up** | Sprache in `ProveItApp` | Ein Ort für die Sprache. Screens bekommen `isGerman` als Parameter. |
| **Gatekeeper** | `AccountGate` | Entscheidet beim Start: Anmeldung, E-Mail-Bestätigung, Profil oder Startseite. |

### Warum keine State-Management-Bibliothek?

Die App hat wenig globalen Zustand: Sprache, Anmeldung, Kaufrechte. Sprache
liegt in `ProveItApp`, Anmeldung kommt als `Stream` von Firebase, Kaufrechte als
`ValueNotifier`. Alles andere ist lokaler Zustand eines Screens (`setState`).
Provider oder Riverpod würden hier mehr Code erzeugen, als sie sparen.
Wächst der globale Zustand, ist Riverpod der nächste Schritt.

## Ablauf einer Runde „Prove It!“

```mermaid
sequenceDiagram
    actor Gruppe
    participant Setup as BluffSetupScreen
    participant Q as QuestionScreen
    participant R as RoleRevealScreen
    participant B as BluffScreen
    participant Rules as BluffRules
    participant Acc as PartyAccount

    Gruppe->>Setup: Spieler und Judges wählen
    Setup->>Rules: recommendedJudges(), maxJudges()
    Setup->>Q: Spiel starten
    Q->>Q: Frage ziehen (RoundDeck)
    loop jede Person
        Gruppe->>Q: geheime Antwort
    end
    Q->>R: alle Antworten
    R->>Rules: drawRoles()
    R-->>Gruppe: Judges, dann Antwort zeigen
    R->>B: BluffRoles
    loop bis eine Person übrig
        Gruppe->>B: Verdächtige eliminieren
    end
    B->>Acc: record() Ergebnis speichern
    B-->>Gruppe: Gewinner und „The Real One“
```

## Daten

### Lokal (`SharedPreferences`)

Alle Schlüssel stehen in `core/constants/storage_keys.dart`.

| Schlüssel | Inhalt |
|---|---|
| `language` | `de` oder `en` |
| `players` | Spielernamen (ohne Konto) bzw. Gäste (mit Konto) |
| `player_groups`, `player_groups_<uid>` | Gruppen als JSON |
| `guest_player_ids` | stabile IDs für Gäste |
| `*_used_*_v1` | bereits gezogene Fragen, Wörter, Kategorien |
| `spark_pending_rounds_<uid>` | Ergebnisse, die noch hochgeladen werden |

### Online (Firestore)

| Sammlung | Inhalt |
|---|---|
| `profiles/<uid>` | Benutzername |
| `usernames/<name>` | reserviert den Namen für eine `uid` |
| `friendships/<a>~<b>` | Anfrage oder Freundschaft |
| `roundResults/<host>~<round>~<player>` | Ergebnis pro Person und Runde |

Zugriffsrechte regelt `firestore.rules`. Einrichtung:
[SETUP_FIREBASE_UND_PLUS.md](SETUP_FIREBASE_UND_PLUS.md).

## Offline-Modus

Ohne Firebase-Konfiguration bleibt `PartyAccount.client` `null`. Dann:

- `AccountGate` zeigt in Debug-Builds direkt die Startseite.
- Spieler kommen aus `PlayerRepository` statt aus der Freundesliste.
- Ergebnisse werden nicht gespeichert.

So laufen Tests und `flutter run` ohne Backend.

## Erweiterung: ein neues Spiel

1. Wert in `GameStyle` ergänzen (Titel, Farben, Bild, Icon).
2. Ordner `features/games/<spiel>/` mit `data/`, `domain/`, `presentation/`.
3. Regeln in `domain/<spiel>_rules.dart`, Tests dazu.
4. Screen auf `PartyRoundLayout` aufbauen.
5. In `GameLandingScreen` den Screen zuordnen.
6. Neuen Deck-Schlüssel in `StorageKeys` eintragen.
