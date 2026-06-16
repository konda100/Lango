import Foundation
import AVFoundation
import Speech

/// Requests and tracks the runtime permissions Lango needs: microphone and
/// speech recognition. Both are required before a conversation can start.
@MainActor
final class PermissionsManager: ObservableObject {
    enum Status: Equatable {
        case unknown
        case granted
        case denied
    }

    @Published var microphone: Status = .unknown
    @Published var speech: Status = .unknown

    var allGranted: Bool { microphone == .granted && speech == .granted }
    var anyDenied: Bool { microphone == .denied || speech == .denied }

    /// Requests both permissions, updating the published statuses.
    func requestAll() async {
        await requestMicrophone()
        await requestSpeech()
    }

    func requestMicrophone() async {
        let granted = await withCheckedContinuation { (continuation: CheckedContinuation<Bool, Never>) in
            AVAudioApplication.requestRecordPermission { granted in
                continuation.resume(returning: granted)
            }
        }
        microphone = granted ? .granted : .denied
    }

    func requestSpeech() async {
        let status = await withCheckedContinuation { (continuation: CheckedContinuation<SFSpeechRecognizerAuthorizationStatus, Never>) in
            SFSpeechRecognizer.requestAuthorization { status in
                continuation.resume(returning: status)
            }
        }
        speech = status == .authorized ? .granted : .denied
    }

    /// Reads current statuses without prompting (used on launch).
    func refresh() {
        switch AVAudioApplication.shared.recordPermission {
        case .granted: microphone = .granted
        case .denied: microphone = .denied
        default: microphone = .unknown
        }

        switch SFSpeechRecognizer.authorizationStatus() {
        case .authorized: speech = .granted
        case .denied, .restricted: speech = .denied
        default: speech = .unknown
        }
    }
}
