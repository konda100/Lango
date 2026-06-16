import Foundation
import Translation

/// A single translation request flowing to a live `TranslationSession`.
struct TranslationRequest {
    let text: String
    let continuation: CheckedContinuation<String?, Never>
}

/// Bridges Apple's on-device Translation framework into a simple async API.
///
/// The Translation framework only hands you a `TranslationSession` from inside the
/// `.translationTask` view modifier, and that session is valid only for the lifetime
/// of the modifier's closure. To translate arbitrary strings on demand, we keep the
/// closure alive by having it consume an `AsyncStream` of requests (see
/// `ConversationView`). Each direction (EN->ES and ES->EN) has its own stream and
/// configuration so both can stay warm during a conversation.
@MainActor
final class TranslationManager: ObservableObject {
    /// Set these to non-nil to trigger `.translationTask` to start a session.
    @Published var enToEsConfiguration: TranslationSession.Configuration?
    @Published var esToEnConfiguration: TranslationSession.Configuration?

    let enToEsStream: AsyncStream<TranslationRequest>
    let esToEnStream: AsyncStream<TranslationRequest>
    private let enToEsContinuation: AsyncStream<TranslationRequest>.Continuation
    private let esToEnContinuation: AsyncStream<TranslationRequest>.Continuation

    init() {
        (enToEsStream, enToEsContinuation) = AsyncStream.makeStream(of: TranslationRequest.self)
        (esToEnStream, esToEnContinuation) = AsyncStream.makeStream(of: TranslationRequest.self)
    }

    /// Warms up both translation directions so the first utterance is fast and any
    /// required language assets are downloaded ahead of time.
    func prepare() {
        if enToEsConfiguration == nil {
            enToEsConfiguration = TranslationSession.Configuration(
                source: Language.english.localeLanguage,
                target: Language.spanish.localeLanguage)
        }
        if esToEnConfiguration == nil {
            esToEnConfiguration = TranslationSession.Configuration(
                source: Language.spanish.localeLanguage,
                target: Language.english.localeLanguage)
        }
    }

    /// Translates `text` spoken in `source` into the other language.
    /// Returns `nil` if translation failed.
    func translate(_ text: String, from source: Language) async -> String? {
        prepare()
        return await withCheckedContinuation { continuation in
            let request = TranslationRequest(text: text, continuation: continuation)
            switch source {
            case .english: enToEsContinuation.yield(request)
            case .spanish: esToEnContinuation.yield(request)
            }
        }
    }
}
