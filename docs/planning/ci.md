# CI is the compiler

Nobody on this project has a Mac (D-01). GitHub Actions (`.github/workflows/ci.yml`, runner `macos-15`) is the only place Swift is compiled and tested. "Verified" in this repo means **the CI run for that commit is green**.

## One-time setup (owner)

On the fork: **Actions tab → "I understand my workflows, go ahead and enable them"**. GitHub disables workflows on forks until this is done. Public repositories get free macOS minutes.

## The feedback loop

1. Push a branch (`master` or `task/**`) or open a PR. CI runs `swift test`, generates the Xcode project, and builds the app for the iOS Simulator.
2. Errors become **annotations** (file, line, message) via `scripts/ci-annotate.sh`. Read them without any token:

```sh
# latest runs for a branch
curl -s "https://api.github.com/repos/Emilio-Guadarrama/epubExtractor/actions/runs?branch=<branch>&per_page=3"
# jobs of a run, then annotations of a job's check run
curl -s "https://api.github.com/repos/Emilio-Guadarrama/epubExtractor/actions/runs/<run_id>/jobs"
curl -s "https://api.github.com/repos/Emilio-Guadarrama/epubExtractor/check-runs/<job_id>/annotations"
```

3. Full logs are uploaded as the `ci-logs` artifact (downloading artifacts needs a signed-in browser). Never put a token in the repo or in chat to automate this.
4. Fix, push, repeat. Expect several rounds on the first run: the code has never been compiled.

## Testing on an iPhone without a Mac

CI cannot run Read-Aloud audio or the Lock Screen. Options for the owner (decision D-13):

- **Sideload an unsigned build (free):** run the workflow manually (**Actions → CI → Run workflow → build_ipa**), download the `EpubReader-unsigned-ipa` artifact, and sign and install it from Windows with a tool such as Sideloadly or AltStore using your own Apple ID. Installs expire after 7 days and must be re-signed. The tool asks for your Apple ID; keep that to yourself, never share it with an agent.
- **Paid Apple Developer Program ($99/year):** TestFlight builds from CI. Needs signing certificates stored as encrypted repository secrets (owner-only, D-02).
- **Rented cloud Mac:** hourly or monthly rental; recurring cost (owner-only).

The smoke-test checklist in the T-00 spec is run by the owner on the device using whichever option is chosen. Report each item pass or fail in the PR.
