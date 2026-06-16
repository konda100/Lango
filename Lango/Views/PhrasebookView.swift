import SwiftUI

/// Saved phrases either person can tap to speak instantly in the other language.
struct PhrasebookView: View {
    @EnvironmentObject private var store: PhrasebookStore
    @EnvironmentObject private var viewModel: ConversationViewModel

    @State private var showingAdd = false

    var body: some View {
        NavigationStack {
            List {
                ForEach(Language.allCases) { language in
                    Section(language.displayName) {
                        let phrases = store.phrases(for: language)
                        if phrases.isEmpty {
                            Text("No phrases yet")
                                .foregroundStyle(.secondary)
                        }
                        ForEach(phrases) { phrase in
                            PhraseRow(phrase: phrase) {
                                viewModel.speakPhrase(phrase)
                            }
                        }
                        .onDelete { offsets in
                            delete(language: language, offsets: offsets)
                        }
                    }
                }
            }
            .navigationTitle("Phrasebook")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        showingAdd = true
                    } label: {
                        Image(systemName: "plus")
                    }
                    .accessibilityLabel("Add phrase")
                }
            }
            .sheet(isPresented: $showingAdd) {
                AddPhraseView { text, language in
                    store.add(text: text, language: language)
                }
            }
        }
    }

    /// Maps the per-language filtered offsets back to the full store indices.
    private func delete(language: Language, offsets: IndexSet) {
        let filtered = store.phrases(for: language)
        let ids = offsets.map { filtered[$0].id }
        let globalOffsets = IndexSet(store.phrases.enumerated()
            .filter { ids.contains($0.element.id) }
            .map { $0.offset })
        store.delete(at: globalOffsets)
    }
}

private struct PhraseRow: View {
    let phrase: Phrase
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack {
                Text(phrase.text)
                    .foregroundStyle(.primary)
                Spacer()
                Image(systemName: "speaker.wave.2.fill")
                    .foregroundStyle(Theme.color(for: phrase.language.opposite))
            }
        }
    }
}

private struct AddPhraseView: View {
    let onSave: (String, Language) -> Void

    @Environment(\.dismiss) private var dismiss
    @State private var text = ""
    @State private var language: Language = .english

    var body: some View {
        NavigationStack {
            Form {
                Picker("Language", selection: $language) {
                    ForEach(Language.allCases) { lang in
                        Text(lang.displayName).tag(lang)
                    }
                }
                .pickerStyle(.segmented)

                Section("Phrase") {
                    TextField("Type a phrase…", text: $text, axis: .vertical)
                        .lineLimit(2...5)
                }
            }
            .navigationTitle("New Phrase")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        onSave(text, language)
                        dismiss()
                    }
                    .disabled(text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                }
            }
        }
    }
}

#Preview {
    PhrasebookView()
        .environmentObject(PhrasebookStore())
        .environmentObject(ConversationViewModel())
}
