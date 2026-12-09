# Prove It – Firebase Spark und Plus

## Online mit Firebase Spark

Android ist im Firebase-Projekt `prove-it-party-202611` registriert. Der
Onlinebetrieb nutzt Firebase Authentication und Cloud Firestore. Blaze,
Cloud Functions und ein Abrechnungskonto sind dafür nicht erforderlich.
Das bestehende Firestore-Standardprojekt hat den Standort `nam5` (USA).
Eine Umstellung des Standorts ist eine separate Entscheidung.
E-Mail/Passwort, Firestore-Regeln und der Ergebnisindex sind bereits eingerichtet.

1. Nur bei einem neuen Projekt in der Firebase-Konsole **Authentication → Loslegen → E-Mail/Passwort**
   öffnen und den Anbieter aktivieren.
2. Firestore-Regeln und den Ergebnisindex mit
   `firebase deploy --only firestore --project prove-it-party-202611` veröffentlichen.
3. `flutter run -d emulator-5554 --dart-define-from-file=define.firebase.json`
   startet Android mit dem gemeinsamen Projekt. Die Datei enthält die öffentlichen
   Firebase-App-Daten und liegt im Repository. Für ein anderes Firebase-Projekt
   die eigene App-Konfiguration in `define.local.json` verwenden. Diese Datei
   wird von Git ignoriert.

`define.firebase.json` enthält `FIREBASE_PROJECT_ID`, `FIREBASE_APP_ID`,
`FIREBASE_MESSAGING_SENDER_ID` und `FIREBASE_API_KEY`.
Passwörter, Servicekonten und private Schlüssel gehören nicht in die Datei.

## Lokal vorführen

`flutter run` ohne Konfiguration startet die bisherige lokale Spielvorschau.
Für Konten ohne echte E-Mail:

1. `firebase emulators:start --project demo-prove-it --only auth,firestore`
2. `flutter run -d emulator-5554 --dart-define=FIREBASE_EMULATOR_HOST=10.0.2.2`
3. `node scripts/firebase_smoke_test.js` prüft Registrierung, Rechte und Ergebnisse.
   Wenn der vorhandene Demo-Export gebraucht wird, beim Start der Emulatoren
   `--import .firebase-emulator-data --export-on-exit` ergänzen.

## Plus und Werbung

- Testwerbung auf Android starten mit
  `flutter run -d emulator-5554 --dart-define=ADMOB_TEST_ADS=true`.
  Für die Online-Vorschau zusätzlich `--dart-define-from-file=define.firebase.json`
  anhängen. Der Schalter gilt nur im Debug-Build und verwendet Googles
  Demo-Anzeigen. In der Gratisversion kann nach jeder dritten abgeschlossenen
  Runde beim Start der nächsten eine Anzeige erscheinen. Zwischen zwei Anzeigen
  liegen mindestens zehn Minuten.
- Die vier Store-Produkte für Monatsabo, Jahresabo, Werbefreiheit und
  „Freunde & Insider“ gehören ins aktuelle RevenueCat-Offering. Entitlements
  sind `plus`, `ad_free` und `friends_pack`. Die öffentlichen App-Schlüssel
  setzt ihr über `REVENUECAT_ANDROID_KEY` und `REVENUECAT_IOS_KEY`.
- Die Android-App-ID von AdMob (`ca-app-pub-9929196094195412~2381014384`) steht
  als Standard in `android/app/build.gradle.kts`. Die Gradle-Property
  `proveItAdmobAppId` überschreibt sie bei Bedarf. Für AdMob braucht iOS den
  Eintrag `GADApplicationIdentifier` in `ios/Runner/Info.plist` und die App
  die passenden `ADMOB_ANDROID_INTERSTITIAL` und `ADMOB_IOS_INTERSTITIAL`.
  Aktiviert die Datenschutznachrichten im AdMob-Projekt. Ohne Anzeigeneinheiten
  erscheint keine Werbung.

## Code kurz erklären

Pfade relativ zu `lib/features/`. Gesamtbild in [ARCHITEKTUR.md](ARCHITEKTUR.md).

- `account/presentation/account_gate.dart` zeigt Anmeldung und E-Mail-Bestätigung.
  `account/data/party_account.dart` liest und schreibt Kontodaten, Freundschaften
  und Spiele in Firestore.
- `firestore.rules` reserviert eindeutige Benutzernamen und begrenzt, wer
  Anfragen annehmen und Ergebnisse schreiben oder lesen darf. Der Gastgeber
  meldet das Ergebnis für sich und bestätigte Freunde. Ein Sieg zählt einen
  Punkt. Der Gastgeber liefert das Spielergebnis, Firestore prüft die
  Schreibberechtigung. Wiederholte Übertragung zählt keine doppelte Runde.
- Beim Löschen eines Kontos entfernt die App das Profil, die Freundschaften
  und den eigenen Verlauf. Ergebnisse anderer Konten bleiben erhalten.
- `account/presentation/friends_screen.dart` enthält Suche und Anfragen,
  `account/presentation/profile_screen.dart` Profil und Plus-Statistik.
  Gespeicherte Plus-Gruppen liegen lokal pro Konto
  (`players/data/player_groups_repository.dart`).
- `monetization/data/party_store.dart` prüft Kaufrechte,
  `monetization/data/party_ads.dart` platziert die Werbung zwischen Runden,
  `monetization/presentation/plus_screen.dart` ist der Shop.
