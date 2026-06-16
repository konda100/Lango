import Foundation

/// A single utterance in the conversation transcript.
///
/// Each message keeps both the recognized original text and its translation so the
/// UI can show large, color-coded subtitles for both participants.
struct ConversationMessage: Identifiable, Equatable {
    let id = UUID()
    /// Which side spoke this message.
    let source: Language
    /// What the speaker said, in their own language.
    let originalText: String
    /// The translation shown/spoken to the other person. `nil` while in flight.
    var translatedText: String?
    /// True while translation is still being produced.
    var isTranslating: Bool
    let timestamp: Date

    var target: Language { source.opposite }

    init(source: Language,
         originalText: String,
         translatedText: String? = nil,
         isTranslating: Bool = true,
         timestamp: Date = Date()) {
        self.source = source
        self.originalText = originalText
        self.translatedText = translatedText
        self.isTranslating = isTranslating
        self.timestamp = timestamp
    }
}
