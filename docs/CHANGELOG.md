# Changelog

Newest first. Entries are added by the implementer in each PR and verified by the auditor.

## Unreleased

- Phase 2b: PDF Read-Aloud (page by page, highlighting, auto-scroll) (iOS Simulator build passed in CI; device smoke test pending)
- Phase 2: EPUB Read-Aloud, background audio, Lock Screen controls (iOS Simulator build passed in CI; device smoke test pending)
- Phase 1: SwiftUI app shell, library, EPUB and PDF readers (iOS Simulator build passed in CI; device smoke test pending)
- Phase 0: library moved to Swift Package Manager, async extraction, parser fixes (Swift package tests passed in CI)
- T-00: Clamp `TextChunker.skipWhitespace` to the text length for offsets past the end, fixing the `skipsWhitespace` test failure.
- Auditor/implementer workflow scaffolding in `docs/`
