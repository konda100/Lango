import SwiftUI

/// Entry point for the Lango pilot.
///
/// Lango is an on-device, two-way speech translator. The pilot focuses on a single,
/// tightly-scoped scenario: two people in the same room sharing one phone
/// (for example a home owner who speaks English and a housekeeper who speaks Spanish).
///
/// Everything runs on-device using Apple frameworks:
///   - Speech (`SFSpeechRecognizer`) for speech-to-text
///   - Translation (`TranslationSession`) for text translation
///   - AVFoundation (`AVSpeechSynthesizer`) for text-to-speech
///
/// No backend, accounts, API keys, or network services are required, which keeps the
/// pilot private, free to run, and easy to hand to a real tester.
@main
struct LangoApp: App {
    var body: some Scene {
        WindowGroup {
            RootView()
        }
    }
}
