import Foundation

/// Persists the user's saved phrases in `UserDefaults`.
///
/// Kept deliberately simple for the pilot; a future version could sync these per
/// household/agency account.
@MainActor
final class PhrasebookStore: ObservableObject {
    @Published private(set) var phrases: [Phrase] = []

    private let defaultsKey = "lango.phrasebook.v1"

    init() {
        load()
    }

    func add(text: String, language: Language) {
        let trimmed = text.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return }
        phrases.append(Phrase(language: language, text: trimmed))
        save()
    }

    func delete(at offsets: IndexSet) {
        phrases.remove(atOffsets: offsets)
        save()
    }

    func phrases(for language: Language) -> [Phrase] {
        phrases.filter { $0.language == language }
    }

    private func load() {
        guard let data = UserDefaults.standard.data(forKey: defaultsKey),
              let decoded = try? JSONDecoder().decode([Phrase].self, from: data) else {
            phrases = Phrase.defaults
            return
        }
        phrases = decoded
    }

    private func save() {
        guard let data = try? JSONEncoder().encode(phrases) else { return }
        UserDefaults.standard.set(data, forKey: defaultsKey)
    }
}
