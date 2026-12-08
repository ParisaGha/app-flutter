# GitHub-Workflow

Repository: `ParisaGha/app-flutter`. Dieses Dokument legt fest, wie das Team
Branches, Commits, Pull Requests und Releases benennt und abläuft.

## Branch-Modell

Wir nutzen **GitHub Flow mit `develop`**: kurze Feature-Branches, die per Pull
Request zusammengeführt werden.

```mermaid
gitGraph
    commit id: "v1.0.0" tag: "v1.0.0"
    branch develop
    checkout develop
    branch feature/imposter-hinweis
    commit id: "feat: Hinweis"
    checkout develop
    merge feature/imposter-hinweis
    branch fix/bombe-timer
    commit id: "fix: Timer"
    checkout develop
    merge fix/bombe-timer
    checkout main
    merge develop tag: "v1.1.0"
```

| Branch | Zweck | Wer pusht |
|---|---|---|
| `main` | Stand, der vorgeführt oder abgegeben wird. Immer lauffähig. | niemand direkt, nur per PR aus `develop` oder `hotfix/*` |
| `develop` | Integrationsstand der laufenden Arbeit | niemand direkt, nur per PR |
| `feature/*` | neue Funktion | eine Person |
| `fix/*` | Fehlerbehebung | eine Person |
| `refactor/*` | Umbau ohne neues Verhalten | eine Person |
| `docs/*` | nur Dokumentation | eine Person |
| `test/*` | nur Tests | eine Person |
| `chore/*` | Abhängigkeiten, Build, Konfiguration | eine Person |
| `hotfix/*` | dringender Fix direkt von `main` | eine Person |

## Branch-Namen

Format: `<typ>/<kurze-beschreibung>` oder `<typ>/<issue-nr>-<kurze-beschreibung>`

Regeln:

- nur Kleinbuchstaben, Ziffern und Bindestriche
- deutsch oder englisch, aber innerhalb eines Namens einheitlich
- höchstens fünf Wörter
- Umlaute ausschreiben: `ae`, `oe`, `ue`, `ss`

| Gut | Schlecht | Warum schlecht |
|---|---|---|
| `feature/12-imposter-hinweis` | `Feature/ImposterHinweis` | Großbuchstaben |
| `fix/bombe-timer-stoppt-nicht` | `fix` | keine Beschreibung |
| `refactor/feature-struktur` | `parisa-branch` | Person statt Inhalt |
| `docs/architektur` | `docs/änderungen` | Umlaut |
| `chore/firebase-auth-7` | `update` | kein Typ |

## Commit-Nachrichten

Wir nutzen [Conventional Commits](https://www.conventionalcommits.org/de/).

```
<typ>(<bereich>): <was, im Imperativ, max. 72 Zeichen>

<optional: warum, nicht wie>

<optional: Refs #12 / Closes #12>
```

**Typen:** `feat`, `fix`, `refactor`, `docs`, `test`, `style` (nur Formatierung),
`chore`, `perf`, `ci`.

**Bereiche:** Feature-Ordner, also `bluff`, `imposter`, `bomb`, `account`,
`players`, `monetization`, `settings`, `home`, `core`.

Beispiele:

```
feat(imposter): Hinweis für Imposter einblendbar machen
fix(bomb): Timer nach Neustart der Runde zurücksetzen
refactor(bluff): Judge-Regeln in BluffRules auslagern
docs: Ordnerstruktur beschreiben
test(players): Gruppen-Repository testen
chore: firebase_auth auf 7.1.0 heben
```

Regeln:

- Ein Commit = eine logische Änderung. Kein „diverse Fixes“.
- Vor jedem Commit laufen `dart format .`, `flutter analyze` und `flutter test`.
- Keine Secrets committen: `define.local.json`, Servicekonten, private Schlüssel.
  `define.firebase.json` enthält nur öffentliche App-Daten und darf ins Repo.

## Pull Requests

1. Branch von `develop` anlegen und aktuell halten:
   `git switch develop`, `git pull`, `git switch -c feature/…`
2. Änderungen committen, Branch pushen.
3. PR gegen `develop` öffnen. Die Vorlage füllt sich automatisch
   (`.github/pull_request_template.md`).
4. Mindestens **ein Review** aus dem Team. Wer den PR geöffnet hat, merged ihn
   nach der Freigabe selbst.
5. **Squash and merge**: Der PR-Titel wird zur Commit-Nachricht, also im
   Conventional-Commits-Format schreiben.
6. Branch nach dem Merge löschen.

### Checkliste vor dem Review

- [ ] CI ist grün (Format, Analyse, Tests)
- [ ] Neue Regeln haben Unit-Tests
- [ ] Neue Texte gibt es auf Deutsch und Englisch
- [ ] Screenshots bei UI-Änderungen
- [ ] Doku angepasst, falls Struktur oder Ablauf sich ändert

### Review-Regeln

- Kommentare sind Vorschläge zum Code, nicht zur Person.
- Präfixe machen die Dringlichkeit klar: `muss:`, `sollte:`, `Frage:`, `nit:`.
- Größere PRs (über ~400 Zeilen) lieber aufteilen.

## Einmalige Einrichtung

`develop` anlegen (nur einmal, von einer Person):

```bash
git switch main
git pull
git switch -c develop
git push -u origin develop
```

Danach in GitHub unter *Settings → General → Default branch* `develop` als
Standard-Branch setzen, damit neue PRs automatisch dorthin zeigen.

### Branch-Schutz

*Settings → Branches → Add rule* für `main` und `develop`:

- Require a pull request before merging, 1 approval
- Require status checks to pass: `analyze-and-test`
- Require branches to be up to date before merging
- Do not allow force pushes, do not allow deletions

## Issues und Labels

Aufgaben laufen über GitHub Issues mit den Vorlagen in `.github/ISSUE_TEMPLATE/`.

| Label | Bedeutung |
|---|---|
| `bug` | Fehler |
| `feature` | neue Funktion |
| `refactor` | Umbau |
| `docs` | Dokumentation |
| `spiel: bluff` / `spiel: imposter` / `spiel: bombe` | betroffenes Spiel |
| `prio: hoch` | blockiert Präsentation oder Abgabe |
| `good first issue` | gut für den Einstieg |

Ein **GitHub Project** (Board) mit den Spalten *Backlog → In Arbeit → Review →
Fertig* zeigt den Stand. Meilensteine: `Abschlusspräsentation 17.12.2026`,
`Abgabe 07.01.2027`.

## Releases und Versionen

Version in `pubspec.yaml` nach [SemVer](https://semver.org/lang/de/):
`MAJOR.MINOR.PATCH+BUILD`.

| Änderung | Beispiel |
|---|---|
| neues Spiel oder großer Umbau | `1.0.0` → `2.0.0` |
| neue Funktion | `1.0.0` → `1.1.0` |
| Fehlerbehebung | `1.1.0` → `1.1.1` |
| jeder Store-Upload | `+1` → `+2` |

Ablauf:

1. PR `develop` → `main`, Version erhöhen, `CHANGELOG.md` ergänzen.
2. Nach dem Merge Tag setzen: `git tag v1.1.0` und `git push origin v1.1.0`.
3. Auf GitHub ein Release zum Tag anlegen, Text aus dem Changelog.

Geplante Tags: `v1.0.0-praesentation` (17.12.2026), `v1.0.0` (Abgabe 07.01.2027).

## Continuous Integration

`.github/workflows/flutter_ci.yml` läuft bei jedem Push und PR auf `main` und
`develop`:

1. `dart format --set-exit-if-changed lib test`
2. `flutter analyze`
3. `flutter test`

Schlägt ein Schritt fehl, darf der PR nicht gemergt werden.

## Häufige Befehle

```bash
# Neuen Branch starten
git switch develop
git pull
git switch -c feature/12-imposter-hinweis

# Vor dem Push prüfen
dart format lib test
flutter analyze
flutter test

# Branch mit develop aktualisieren
git fetch origin
git rebase origin/develop
```
