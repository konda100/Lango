# Lango architecture

This document covers (1) the **pilot** architecture as implemented in this repo, and
(2) the **future** architecture (remote calls + more languages) so the pilot fits a
larger plan.

---

## 1. Pilot architecture (on-device, in this repo)

Everything runs on the phone. There is no server.

```mermaid
flowchart TB
    subgraph Device["iPhone (iOS 18+)"]
        direction TB
        UI["SwiftUI UI<br/>ConversationView · SpeakerPanel · TranscriptView · PhrasebookView"]
        VM["ConversationViewModel<br/>(turn-taking + orchestration)"]
        ASR["SpeechRecognizer<br/>Apple Speech (SFSpeechRecognizer)"]
        MT["TranslationManager<br/>Apple Translation (TranslationSession)"]
        TTS["SpeechSynthesizer<br/>AVSpeechSynthesizer"]
        Store["PhrasebookStore<br/>(UserDefaults)"]

        UI <--> VM
        VM --> ASR
        VM --> MT
        VM --> TTS
        UI <--> Store
        VM --> Store
    end

    Mic["🎤 Microphone"] --> ASR
    TTS --> Speaker["🔊 Speaker"]
```

### Pilot in-person flow (tap-to-talk)

```mermaid
sequenceDiagram
    participant O as Owner (English)
    participant App as Lango
    participant M as Maid (Spanish)

    O->>App: Tap blue "English" button
    App->>App: SFSpeechRecognizer(en-US) starts
    O->>App: Speaks "Please clean the kitchen"
    App-->>O: Live subtitle (partial transcript)
    O->>App: Tap "English" again (stop)
    App->>App: TranslationSession EN→ES
    App->>M: 🔊 Speaks "Por favor limpia la cocina"
    App-->>M: Large orange subtitle
    M->>App: Tap orange "Español" button
    M->>App: Speaks "Sí, ¿a qué hora?"
    App->>App: TranslationSession ES→EN
    App->>O: 🔊 Speaks "Yes, at what time?"
```

### Why these choices

- **Tap-to-talk** instead of always-on: removes the need for speaker diarization and
  cross-talk handling in V1. The single active side is enforced in `ConversationViewModel`
  (the other button is disabled while one side records).
- **Two persistent translation sessions**: Apple only vends a `TranslationSession` inside
  the `.translationTask` view modifier, and only for that closure's lifetime. So
  `ConversationView` installs two `.translationTask` modifiers (EN→ES and ES→EN) whose
  closures stay alive by consuming an `AsyncStream` of `TranslationRequest`s produced by
  `TranslationManager`. This keeps both directions "warm" for fast turns.
- **Swappable services**: ASR/MT/TTS are isolated classes, so a cloud provider can be
  substituted later without changing the UI or view model.

---

## 2. Future architecture (remote translated calls + scale)

When the in-person experience is validated and you want **two people on two phones in
different locations**, you add a thin real-time backend. The on-device pipeline pattern
stays the same; it just runs server-side per stream (or stays on-device with translated
audio relayed).

```mermaid
flowchart LR
    subgraph A["User A phone (English)"]
        AUi[App UI]
        AAud[Audio I/O]
    end
    subgraph B["User B phone (Spanish)"]
        BUi[App UI]
        BAud[Audio I/O]
    end

    subgraph Cloud["Backend"]
        WS["Realtime service<br/>(WebSocket/gRPC)<br/>session manager"]
        Pipe["ASR → MT → TTS<br/>per direction"]
        API["REST API<br/>auth · profiles · call signaling"]
        DB[("Postgres<br/>users · sessions · phrasebooks")]
    end

    AAud <--> WS
    BAud <--> WS
    WS --> Pipe
    Pipe --> WS
    AUi <--> API
    BUi <--> API
    API <--> DB
```

### Remote call flow

```mermaid
sequenceDiagram
    participant A as User A (EN)
    participant S as Backend
    participant B as User B (ES)

    A->>S: Call B (signaling)
    S->>B: Incoming call
    B->>S: Accept (both open audio streams)
    A->>S: Stream audio (EN)
    S->>S: ASR(EN) → MT(EN→ES) → TTS(ES)
    S->>B: Translated audio + captions (ES)
    B->>S: Stream audio (ES)
    S->>S: ASR(ES) → MT(ES→EN) → TTS(EN)
    S->>A: Translated audio + captions (EN)
    A->>S: Hang up → tear down session
```

### Scaling to more languages

- Add cases to the `Language` enum (locale ids, colors, voices).
- Route any new pair, falling back to **pivoting through English** when a direct pair
  isn't supported (e.g. Hindi → English → Spanish), then optimize to direct pairs as
  models/providers allow.
- Reuse the same per-language UI profile; only phrasebooks and domain vocabulary change
  per vertical (home helper, shop/restaurant, clinic, etc.).

---

## 3. Data & privacy posture

- **Pilot:** no audio or transcripts leave the device; nothing is uploaded; only the
  phrasebook is stored locally in `UserDefaults`.
- **Future:** do not persist raw audio by default; make transcript storage opt-in with
  clear terms; keep call metadata minimal. This privacy stance is a genuine
  differentiator for in-home and clinical use.
```
