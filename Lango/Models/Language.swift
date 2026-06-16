import Foundation

/// The two languages supported by the pilot.
///
/// The pilot is intentionally locked to English <-> Spanish so the UI needs no
/// language picker. Additional pairs (e.g. Hindi, Tamil, Telugu) can be added later
/// by extending this enum and the routing in `ConversationViewModel`.
enum Language: String, CaseIterable, Identifiable, Codable {
    case english
    case spanish

    var id: String { rawValue }

    /// Human readable name shown in the UI.
    var displayName: String {
        switch self {
        case .english: return "English"
        case .spanish: return "Español"
        }
    }

    /// Short label used on compact controls.
    var shortLabel: String {
        switch self {
        case .english: return "EN"
        case .spanish: return "ES"
        }
    }

    /// A friendly greeting used as a hint on the speak buttons.
    var prompt: String {
        switch self {
        case .english: return "Tap and speak in English"
        case .spanish: return "Toca y habla en español"
        }
    }

    /// BCP-47 locale identifier used for speech recognition.
    var speechRecognitionLocaleIdentifier: String {
        switch self {
        case .english: return "en-US"
        case .spanish: return "es-ES"
        }
    }

    /// BCP-47 language used for speech synthesis (text-to-speech).
    var synthesisLanguageCode: String {
        switch self {
        case .english: return "en-US"
        case .spanish: return "es-ES"
        }
    }

    /// `Locale.Language` used by the Translation framework.
    var localeLanguage: Locale.Language {
        switch self {
        case .english: return Locale.Language(identifier: "en")
        case .spanish: return Locale.Language(identifier: "es")
        }
    }

    /// The other side of the conversation.
    var opposite: Language {
        switch self {
        case .english: return .spanish
        case .spanish: return .english
        }
    }
}
