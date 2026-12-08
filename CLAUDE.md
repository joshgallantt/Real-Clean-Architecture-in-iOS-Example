# Clean Architecture for iOS

A public teaching example: a shopping app in SwiftUI and Swift 6, built as local Swift packages so the compiler enforces every boundary. `README.md` walks one tap through every layer; `docs/architecture.md` and `docs/testing.md` are the reference. The words there must match the code: a change that makes a sentence untrue changes the sentence too.

## Commands

- Is the change good: `dune check` (ends with `Checked`). It runs the rules in `dune/rules/`, the examples, the package graph, the layers, dead code and `Scripts/test.sh`.
- Tests: `Scripts/test.sh` runs everything (ends `Passed`); `Scripts/test.sh unit`, `acceptance` or `snapshot` runs one tier; `Scripts/test.sh Bag` one module. Build only: `Scripts/test.sh --build`.
- The repository's own checks run beside Dune's and are not replaced by them: `Scripts/architecture.sh` (keystone-swift, rules in `keystone-swift.json`) and `Scripts/dead-code.sh` (Periphery, against `.periphery.baseline.json`). `.githooks/pre-commit` runs both with `Scripts/change-size.sh` and `Scripts/baselines.sh`.
- One `xcodebuild` at a time on a machine: two runs on one simulator fail in ways that look real. Logs are in `.test-logs/`.

## What the repository does not say

- Work is committed to `main`; `dune/doors.json` is in solo mode. Push only when asked.
- `dune/baseline.json` lists what the rules found in code written before them, mostly comments. It only goes down: clean the files a change touches, and run `dune lint --tighten`. The same holds for the other three baselines (`unmapped` in `dune/features.json`, `dune/layers.json`, `dune/dead.json`): a change never adds to one, however large it is. A number rises only when Dune itself finds more, and `Scripts/baselines.sh` refuses the commit otherwise. Do not run `dune lint --baseline` or `dune examples --baseline` to get past a finding.
- The existing comments cite the books the design comes from. Do not open a file only to remove them; do remove them from a file being changed for another reason, and write none.
- A snapshot is recorded again only when a change alters what is drawn; look at the old and the new image first.
- Every acceptance test is named "The user …" and speaks through the one driver, `User`, in its target's `Support/User.swift`. A new one is promised in `dune/features.json`.
- A feature in `dune/features.json` is something a shopper would name, with a walk of its own (`dune app run NAME`) whose proof shows what the walk did. A walk starts from the stand-ins the map declares, which replace only what is outside the app (the catalog service, the payment service, what the device kept); `App/Composition/StandIns.swift` is the only code that reads a launch argument, in a debug build only. A walk signs up and fills the bag through the screens: no launch argument puts state in the app.
- No Combine, locks, `@unchecked Sendable`, sleeps or yields; the rules refuse them. Values arrive as `AsyncStream` (`Library/Broadcast`), a delay takes `any Clock<Duration>` through the initialiser, and a test moves a `TestClock` or awaits an event.
- Each repository holds its value in memory and keeps it in `UserDefaults`, the one data source on the device. No store is `async`, and the app writes no files of its own.
- Apple's stores sit behind protocols the app owns, with a thin adapter and an in-memory fake. A stored key or format is a one-way door: do not change one, and keep the small test that pins it.
