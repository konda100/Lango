import Foundation
import Combine
import SwiftUI

/// Orchestrates the full conversation pipeline:
/// microphone -> speech recognition -> translation -> text-to-speech, plus the
/// transcript shown on screen.
///
/// The pilot uses an explicit "tap your side, speak, tap again" turn-taking model.
/// This avoids the hardest part of always-on translation (knowing who is speaking and
/// handling cross-talk) while still feeling fast and hands-light for two people sharing
/// one device. Continuous voice-activity detection is a natural follow-up.
@MainActor
final class ConversationViewModel: ObservableObject {
    @Published private(set) var messages: [ConversationMessage] = []
    /// The side currently recording, or `nil` when idle.
    @Published private(set) var activeSide: Language?
    /// Live partial transcript for the active speaker.
    @Published private(set) var liveTranscript: String = ""
    @Published var errorMessage: String?

    let speechRecognizer = SpeechRecognizer()
    let translationManager = TranslationManager()
    let synthesizer = SpeechSynthesizer()

    private var cancellables = Set<AnyCancellable>()

    init() {
        speechRecognizer.$transcript
            .receive(on: RunLoop.main)
            .sink { [weak self] text in
                guard let self, self.activeSide != nil else { return }
                self.liveTranscript = text
            }
            .store(in: &cancellables)

        speechRecognizer.$errorMessage
            .compactMap { $0 }
            .receive(on: RunLoop.main)
            .sink { [weak self] message in
                self?.errorMessage = message
                self?.activeSide = nil
            }
            .store(in: &cancellables)
    }

    var isRecording: Bool { activeSide != nil }

    /// Warms up translation so the first turn is responsive.
    func prepare() {
        translationManager.prepare()
    }

    /// Toggles recording for a given side. Tapping the active side stops and processes.
    func toggle(side: Language) {
        if activeSide == side {
            finishTurn()
        } else if activeSide == nil {
            startTurn(side: side)
        }
        // Ignore taps on the other side while one side is already recording.
    }

    private func startTurn(side: Language) {
        synthesizer.stop()
        errorMessage = nil
        liveTranscript = ""
        activeSide = side
        speechRecognizer.start(language: side)
    }

    private func finishTurn() {
        guard let side = activeSide else { return }
        let recognized = speechRecognizer.stop()
        activeSide = nil
        liveTranscript = ""
        guard !recognized.isEmpty else { return }
        translateAndSpeak(text: recognized, from: side)
    }

    /// Sends a saved phrase straight through translation + speech, no recording needed.
    func speakPhrase(_ phrase: Phrase) {
        synthesizer.stop()
        translateAndSpeak(text: phrase.text, from: phrase.language)
    }

    private func translateAndSpeak(text: String, from source: Language) {
        var message = ConversationMessage(source: source, originalText: text)
        messages.append(message)
        let id = message.id

        Task {
            let translation = await translationManager.translate(text, from: source)
            guard let index = messages.firstIndex(where: { $0.id == id }) else { return }
            message = messages[index]
            message.isTranslating = false
            if let translation, !translation.isEmpty {
                message.translatedText = translation
                messages[index] = message
                synthesizer.speak(translation, in: source.opposite)
            } else {
                message.translatedText = nil
                messages[index] = message
                errorMessage = "Couldn't translate that. Make sure the \(source.opposite.displayName) language is downloaded in Settings > Translate."
            }
        }
    }

    func clearTranscript() {
        synthesizer.stop()
        messages.removeAll()
    }
}
