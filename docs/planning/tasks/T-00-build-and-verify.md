# T-00: Make Phases 0 to 2b build and pass on macOS

**Branch:** `task/T-00-build-and-verify` **Effort:** medium **Depends on:** D-01 (decided: GitHub Actions `macos-15` is the only build environment; Actions must be enabled on the fork), D-13 for the device smoke test

## Context

Phases 0 to 2b (library package, SwiftUI app shell, EPUB and PDF Read-Aloud) were written on Windows with no Swift compiler. They have never been built, tested or run. This task turns that code into a verified baseline. Nothing is built on top of it until this passes.

## Scope

Whole repository, but only to fix what fails: `Package.swift`, `Sources/EpubExtractor`, `Sources/ReadAloudCore`, `Tests/`, `App/`, `project.yml`.

## How to work this task

Codex has no macOS either. Iterate through CI: push to `task/T-00-build-and-verify`, read the annotations of the failed run (`docs/planning/ci.md`), fix, push again. First CI iteration also validates `.github/workflows/ci.yml` and `scripts/ci-annotate.sh`; fix them if they are wrong (they are in scope for this task only). The smoke test below is run by the **owner** on the iPhone from the CI-built unsigned .ipa; Codex provides the build and the checklist, the owner reports pass/fail per item.

## Acceptance criteria

- [ ] CI is green on the PR head commit: `swift test` passes (Swift 6 toolchain on `macos-15`). Failing tests are fixed by correcting the code or the test, and the PR says which and why.
- [ ] `xcodegen` generates `EpubReader.xcodeproj`, and the app builds for the iPhone 15 simulator in Swift 6 language mode with no data-race diagnostics. Warnings that indicate real concurrency problems are fixed, not silenced.
- [ ] Dependency versions resolve (`AEXML` 4.6.1+, `ZIPFoundation` 0.9.19+). If a product or API name differs from `Package.swift` or the code, fix it and list it.
- [ ] Smoke test on the owner's iPhone 15 (unsigned .ipa from the manual `build_ipa` CI run, signed by the owner), recorded as a short checklist in the PR (pass/fail each):
  1. Import `Tests/EpubExtractorTests/Fixtures/Metamorphosis-jackson.epub` and `spanish-tales-epub3.epub` from Files; covers or placeholders appear.
  2. Open each; text shows; Contents sheet opens and jumps; text size changes; previous/next section work.
  3. Read-Aloud: play, the word and sentence are highlighted, the view follows, pause/resume, sentence skip, speed change, section auto-advance.
  4. Lock the screen while playing: audio continues; Lock Screen shows title, author and cover; play/pause and next/previous work.
  5. Import a text PDF: page shows, Read-Aloud highlights words on the page and advances pages.
  6. Import a scanned or image-only PDF: pressing play shows the "no selectable text" message, no crash.
  7. Relaunch the app: library and reading position persist.
- [ ] Every code change is listed in the PR with the compiler error or test failure that forced it.
- [ ] `docs/CHANGELOG.md` entries for Phases 0 to 2b are updated from "unverified, not compiled" to the verified status.

## Out of scope

Any design change, new feature, refactor not forced by a failure, dependency upgrade not required to build, changes to the Read-Aloud behavior. If a behavior looks wrong during the smoke test, record it in the PR as a finding; do not fix it here unless it blocks a criterion above.

## Tests

- Targeted while working: `swift test --filter ReadAloudCoreTests`, then `--filter EpubExtractorTests`.
- Full suite once at the end: see `docs/planning/review-config.md`.
- Required screenshots: none beyond the smoke-test checklist (one screenshot of the Read-Aloud highlight is welcome).

## Documentation

CHANGELOG as above. If `README.md` build steps are wrong, correct them.

## Invariants the auditor will check

Read-Aloud, background audio and Lock Screen controls intact; delegate callbacks still hop to the main actor with Sendable payloads; SwiftData model unchanged (defaults, no unique); no `@unchecked Sendable` added without a comment; hrefs stay confined to the extracted folder; no secrets.

## Known risks to look at first

These are the spots most likely to fail to compile, flagged by the author:

- `SpeechEngine`: Swift 6 isolation of `MPRemoteCommand` handlers and `NotificationCenter` observers; the `@unchecked Sendable` delegate; `@Observable` with `didSet`.
- `ReaderTextView` and `PDFReaderView`: `UIViewRepresentable` coordinators and `Task { @MainActor ... }` inside `updateUIView`.
- `Package.swift`: `ZIPFoundation` unzip API (`FileManager.unzipItem`) and `AEXML` product names.
- `Epub`: `Sendable` conformance with `any EpubContentParser`.
- `PlainTextExtractor`: `String.range(of:range:)` and `Substring` usage.
- `project.yml`: XcodeGen `info:` plist keys and package product wiring.
