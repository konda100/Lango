# AGENTS.md

## Cursor Cloud specific instructions

### What this project is (and where it can run)
Lango is a **native iOS / SwiftUI app** (single Xcode project `Lango.xcodeproj`, bundle id
`com.lango.pilot`). It is 100% on-device with **no backend, no services, no database, and no
package-managed dependencies** (no SPM/CocoaPods/npm, no lockfiles). See `README.md` for the
product overview and the macOS/Xcode build steps.

A full build/run requires **macOS + Xcode 16+ and a physical iPhone on iOS 18+** (it uses
`Speech`, `Translation`, `AVFoundation`, `SwiftUI`, `Combine`). **This cannot be built or run
on the Linux cloud VM.** Do not attempt `xcodebuild` here — there is no Xcode/macOS SDK.

### What you CAN do on this Linux VM
The open-source Swift toolchain (Swift 6.x, installed via `swiftly`) is available. `swift` and
`swiftc` are on `PATH` in new shells (env is sourced from
`~/.local/share/swiftly/env.sh`, wired into both `~/.profile` and `~/.bashrc`). If a
non-interactive shell can't find `swift`, run `. ~/.local/share/swiftly/env.sh` first.

- **Syntax check the whole codebase (closest thing to a "lint"/"build" here):**
  `swiftc -parse` validates syntax without resolving Apple-only imports, so it works on all
  files. Example: `find Lango -name '*.swift' -print0 | xargs -0 -n1 swiftc -parse -o /dev/null`.
  There is **no configured linter** (no `.swiftlint.yml`); use `-parse` as the lint gate.

- **Compile & run the framework-independent core logic:** only the `Foundation`-only model
  files compile/typecheck on Linux — `Lango/Models/Language.swift`, `Lango/Models/Phrase.swift`,
  and `Lango/Models/ConversationMessage.swift`. You can build+run them together with a small
  `main.swift` driver, e.g.:
  `swiftc Lango/Models/Language.swift Lango/Models/Phrase.swift Lango/Models/ConversationMessage.swift main.swift -o /tmp/lango_core && /tmp/lango_core`.
  Keep any such driver **outside** the repo (e.g. in `/tmp`) so app source stays unmodified.

### Non-obvious gotchas
- **`PhrasebookStore.swift` looks Foundation-only but is not.** It `import`s only `Foundation`
  yet uses `ObservableObject`/`@Published` (from `Combine`, Apple-only), so it will **not**
  typecheck on Linux — only `-parse` works for it. The same applies to every file importing
  `SwiftUI`/`Combine`/`Speech`/`AVFoundation`/`Translation`.
- **The app has never been compiled in Xcode** (authored in CI). Expect to resolve minor
  signing/SDK details on first real macOS build; that work is not possible from this VM.
- There is nothing to install per run (no dependency manifest), so the startup update script is
  effectively a no-op that just ensures the Swift toolchain is present.
