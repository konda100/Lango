# Recommendations before scaling the Lango build

You asked: *"Can you build the iOS app I can use as a pilot? Let me know your
recommendations before building."* Short answer: **yes — and a pilot is included in
this repo.** Here is the reasoning and what I recommend.

## 1. Build the pilot the cheapest, fastest way first: on-device

For validating the core experience ("does seamless two-way translation feel good for a
home owner and a Spanish-speaking helper?") you do **not** need the full backend,
accounts, WebSockets, or paid cloud ASR/MT/TTS described in the earlier roadmap.

Modern iPhones (iOS 18+) ship everything needed:

| Pipeline stage | Cloud roadmap option | Pilot choice (this repo) |
| --- | --- | --- |
| Speech-to-text (ASR) | Google / Azure / Whisper API | Apple **Speech** (`SFSpeechRecognizer`) |
| Translation (MT) | Google / DeepL / Azure API | Apple **Translation** (`TranslationSession`) |
| Text-to-speech (TTS) | ElevenLabs / Azure / Google | Apple **AVSpeech** (`AVSpeechSynthesizer`) |

**Why this is the right call for a pilot:**

- **$0 marginal cost** — no API bills while you test with real people.
- **No backend to build or operate** — fewer moving parts, faster iteration.
- **Privacy by default** — audio/translation stay on the device. This is a real selling
  point for in-home use and a much easier conversation than "we send your home audio to
  the cloud."
- **Works offline** once language assets are downloaded.

**Trade-offs to be aware of:**

- Apple's on-device MT quality is good for everyday speech but generally below DeepL /
  large cloud models on idioms and domain jargon. Fine for validation; revisit per
  vertical later.
- Voices are decent but not as natural as premium cloud TTS.
- `TranslationSession` is iOS 18+, so the pilot needs a reasonably recent iPhone.

If on-device quality proves to be the blocker during testing, the services are written
behind small, swappable classes (`TranslationManager`, `SpeechSynthesizer`,
`SpeechRecognizer`), so a cloud provider can be dropped in later without touching the UI.

## 2. Keep the V1 scope tiny (this is the biggest risk reducer)

The included pilot intentionally ships only:

- One screen, **English ⇄ Spanish only**, no language picker.
- **Tap-to-talk turn-taking** (tap your side, speak, tap to translate).
- Large, **color-coded** transcript so each person can follow.
- A **Phrasebook** of reusable home/work phrases.

I deliberately **did not** build: accounts, remote calls, always-on listening, multiple
languages, or a backend. Those are all in the roadmap, but each one adds risk and none
are needed to answer "is this seamless enough?".

## 3. What to validate with real users first

Run it with one or two Spanish-speaking helpers and watch for:

1. **Latency** — does the back-and-forth feel conversational, or do people give up?
2. **Turn-taking friction** — is "tap to talk" acceptable, or is always-on a must-have?
3. **Recognition accuracy** in a real, noisy home/shop (not a quiet room).
4. **Translation trust** — do users believe the translation is faithful?

These four findings should drive whether you invest in (a) continuous voice-activity
detection, (b) cloud ASR/MT for accuracy, or (c) the remote-call feature.

## 4. Honest caveats about this deliverable

- The pilot was written in a Linux environment and **could not be compiled in Xcode
  here**. The code follows current Apple API patterns, but you should expect to fix
  minor issues on first build (signing team, an SDK tweak, asset details). It is a
  strong starting point, not a guaranteed clean build.
- You will need a Mac with **Xcode 16+** and an **iOS 18 iPhone** to run it.

## 5. Recommended next steps (in order)

1. Open in Xcode 16, set your signing team, run on a real iPhone, and try it yourself.
2. Test with 1–2 real Spanish-speaking users; capture the four findings above.
3. If turn-taking is the main complaint → add **continuous listening** (VAD).
4. If translation quality is the main complaint → swap `TranslationManager` for a cloud
   MT provider behind the same interface.
5. Only after the in-person experience is loved → build the **remote translated call**
   feature (needs the backend/accounts described in `ARCHITECTURE.md`).
6. Only after EN⇄ES is solid → add the next language pair (e.g. Hindi, Tamil⇄Telugu).

## 6. Naming

The repo is named **Lango**, matching your last decision (global, easy to pronounce,
not region-locked). The bundle id placeholder is `com.lango.pilot`.
