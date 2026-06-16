import Foundation

/// A saved, reusable phrase shown in the Phrasebook tab.
///
/// Phrases let either person tap a common instruction or reply and have it spoken
/// aloud in the other language instantly, without speaking. This is one of the
/// pilot's key differentiators versus generic translators.
struct Phrase: Identifiable, Codable, Equatable {
    var id: UUID
    /// The language the phrase is authored in.
    var language: Language
    /// The phrase text in `language`.
    var text: String

    init(id: UUID = UUID(), language: Language, text: String) {
        self.id = id
        self.language = language
        self.text = text
    }
}

extension Phrase {
    /// Default phrases tailored to the home-helper / small-business wedge.
    static let defaults: [Phrase] = [
        Phrase(language: .english, text: "Please clean the kitchen today."),
        Phrase(language: .english, text: "Can you come at 9 AM tomorrow?"),
        Phrase(language: .english, text: "Thank you, that looks great."),
        Phrase(language: .english, text: "Where do you keep the supplies?"),
        Phrase(language: .spanish, text: "Voy a llegar un poco tarde hoy."),
        Phrase(language: .spanish, text: "Necesito comprar productos de limpieza."),
        Phrase(language: .spanish, text: "Ya terminé, ¿algo más?"),
        Phrase(language: .spanish, text: "No entendí, ¿puede repetir?")
    ]
}
