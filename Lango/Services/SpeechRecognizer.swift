import Foundation
import AVFoundation
import Speech

/// Streams microphone audio into `SFSpeechRecognizer` and publishes a live transcript.
///
/// The recognizer is created per-utterance with the locale of whichever side is
/// currently speaking, so the same shared device handles both English and Spanish.
@MainActor
final class SpeechRecognizer: ObservableObject {
    /// Live (partial) transcript for the utterance currently being spoken.
    @Published private(set) var transcript: String = ""
    /// True while audio is being captured.
    @Published private(set) var isRecording: Bool = false
    /// Set when something goes wrong so the UI can surface it.
    @Published var errorMessage: String?

    private let audioEngine = AVAudioEngine()
    private var request: SFSpeechAudioBufferRecognitionRequest?
    private var task: SFSpeechRecognitionTask?
    private var recognizer: SFSpeechRecognizer?

    /// Begins listening in the given language. Any previous session is stopped first.
    func start(language: Language) {
        stopAudioEngine()
        transcript = ""
        errorMessage = nil

        let locale = Locale(identifier: language.speechRecognitionLocaleIdentifier)
        guard let recognizer = SFSpeechRecognizer(locale: locale) else {
            errorMessage = "Speech recognition is not supported for \(language.displayName)."
            return
        }
        guard recognizer.isAvailable else {
            errorMessage = "Speech recognition is temporarily unavailable. Try again."
            return
        }
        self.recognizer = recognizer

        let request = SFSpeechAudioBufferRecognitionRequest()
        request.shouldReportPartialResults = true
        // Prefer fully on-device recognition so audio stays on the phone. Falls back to
        // Apple's server recognition only if on-device isn't available for this locale.
        request.requiresOnDeviceRecognition = recognizer.supportsOnDeviceRecognition
        self.request = request

        do {
            let audioSession = AVAudioSession.sharedInstance()
            try audioSession.setCategory(.playAndRecord,
                                         mode: .measurement,
                                         options: [.duckOthers, .defaultToSpeaker])
            try audioSession.setActive(true, options: .notifyOthersOnDeactivation)
        } catch {
            errorMessage = "Could not configure audio: \(error.localizedDescription)"
            return
        }

        let inputNode = audioEngine.inputNode
        let format = inputNode.outputFormat(forBus: 0)
        inputNode.installTap(onBus: 0, bufferSize: 1024, format: format) { [weak request] buffer, _ in
            request?.append(buffer)
        }

        audioEngine.prepare()
        do {
            try audioEngine.start()
        } catch {
            errorMessage = "Could not start the microphone: \(error.localizedDescription)"
            stopAudioEngine()
            return
        }

        isRecording = true
        task = recognizer.recognitionTask(with: request) { [weak self] result, error in
            guard let self else { return }
            Task { @MainActor in
                if let result {
                    self.transcript = result.bestTranscription.formattedString
                }
                if error != nil {
                    self.stopAudioEngine()
                }
            }
        }
    }

    /// Stops listening and returns the final recognized text (trimmed).
    @discardableResult
    func stop() -> String {
        let finalText = transcript.trimmingCharacters(in: .whitespacesAndNewlines)
        stopAudioEngine()
        return finalText
    }

    private func stopAudioEngine() {
        if audioEngine.isRunning {
            audioEngine.stop()
        }
        audioEngine.inputNode.removeTap(onBus: 0)
        request?.endAudio()
        task?.cancel()
        request = nil
        task = nil
        isRecording = false
    }
}
