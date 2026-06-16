# Lango

**Talk in your language. They hear theirs.**

Lango is an on-device, two-way speech translator for two people sharing one phone.
This repository contains the **iOS pilot**: a tightly-scoped MVP for the
**English ⇄ Spanish** "home owner / housekeeper" (and "business owner / employee")
scenario described in the product brief.

The pilot deliberately runs **100% on-device** using Apple frameworks — no backend,
no accounts, no API keys, no per-translation cost — so you can install it and validate
the core question quickly: *does two-way translation actually feel seamless enough to
use in a real home or shop?*

---

## What it does

- One screen, two big color-coded buttons: 🔵 **English** and 🟠 **Español**.
- Each person taps their side, speaks, then taps again. Lango:
  1. transcribes their speech (Apple **Speech** framework),
  2. translates it (Apple **Translation** framework),
  3. **speaks the translation aloud** in the other language (Apple **AVSpeech**), and
  4. shows large, color-coded subtitles for both the original and the translation.
- A **Phrasebook** tab with common home/work phrases that either person can tap to
  speak instantly in the other language (no talking required).

> The pilot uses explicit "tap-to-talk" turn-taking. This avoids the hardest part of
> always-on translation (knowing who is speaking and handling cross-talk) while still
> feeling fast for two people sharing a device. Continuous, hands-free listening is the
> natural next step — see [`docs/ARCHITECTURE.md`](docs/ARCHITECTURE.md).

---

## Requirements

- **Xcode 16** or newer (the project uses Xcode 16 file-system synchronized groups).
- **iOS 18.0+** device — the programmatic `TranslationSession` API requires iOS 18.
- A **physical iPhone** is strongly recommended. The Simulator's microphone and
  speech recognition support is limited, and Translation language downloads behave best
  on device.
- First run will prompt to **download the English and Spanish translation/voice assets**
  (Settings ▸ Translate). This is a one-time, on-device download.

## Build & run

1. Open `Lango.xcodeproj` in Xcode 16+.
2. Select the **Lango** scheme and your connected iPhone.
3. Set your Apple **Team** under *Signing & Capabilities* (the bundle id is
   `com.lango.pilot` — change it if needed for your account).
4. Press **Run**. Grant **Microphone** and **Speech Recognition** when prompted.

There are no third-party dependencies to install.

---

## Project layout

```
Lango.xcodeproj/           Xcode project (file-system synchronized groups)
Lango/
  LangoApp.swift           App entry point
  Theme.swift              Per-speaker colors
  Models/                  Language, ConversationMessage, Phrase
  Services/                Speech recognition, Translation, Text-to-speech, Permissions
  ViewModels/              ConversationViewModel, PhrasebookStore
  Views/                   RootView, ConversationView, SpeakerPanel, TranscriptView, ...
  Assets.xcassets/         App icon + accent color
docs/
  RECOMMENDATIONS.md       Recommendations before scaling the build
  ARCHITECTURE.md          Architecture + flow diagrams (in-person and remote)
```

## Adding more languages later

The pilot is locked to English ⇄ Spanish for UX simplicity, but the design generalizes.
To add a pair such as Hindi, extend the `Language` enum (locale identifiers + colors)
and the translation routing in `ConversationViewModel` / `TranslationManager`. The same
UI pattern is reused per language profile. See [`docs/ARCHITECTURE.md`](docs/ARCHITECTURE.md).

## Status

This is a **pilot / proof-of-concept**, not production software. It was authored in a
Linux CI environment and **has not been compiled in Xcode** — expect to resolve minor
signing/SDK details on first build. See `docs/RECOMMENDATIONS.md` for the honest
assessment and next steps.
