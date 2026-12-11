# Mitarbeiten

Kurzfassung. Details stehen in `docs/`.

1. **Issue** anlegen oder übernehmen (Vorlagen unter *New issue*).
2. **Branch** von `develop`: `feature/12-kurze-beschreibung`
   → [Branch-Namen](docs/GITHUB_WORKFLOW.md#branch-namen)
3. **Code** nach [CODE_STANDARDS.md](docs/CODE_STANDARDS.md) am richtigen Ort
   ablegen → [ORDNERSTRUKTUR.md](docs/ORDNERSTRUKTUR.md)
4. **Prüfen**:

   ```bash
   dart format lib test
   flutter analyze
   flutter test
   ```

5. **Commit** im Format `feat(imposter): Hinweis einblenden`
   → [Commit-Nachrichten](docs/GITHUB_WORKFLOW.md#commit-nachrichten)
6. **Pull Request** gegen `develop`, ein Review abwarten, dann
   *Squash and merge*.

Fragen zur Struktur: [ARCHITEKTUR.md](docs/ARCHITEKTUR.md).
