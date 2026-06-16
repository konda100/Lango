import SwiftUI

/// Scrolling transcript of the conversation with large, color-coded bubbles.
/// Each bubble shows the original line and, beneath it, the translation the other
/// person hears.
struct TranscriptView: View {
    let messages: [ConversationMessage]
    let liveTranscript: String
    let activeSide: Language?

    var body: some View {
        ScrollViewReader { proxy in
            ScrollView {
                LazyVStack(spacing: 12) {
                    if messages.isEmpty && activeSide == nil {
                        EmptyConversationHint()
                            .padding(.top, 40)
                    }

                    ForEach(messages) { message in
                        MessageBubble(message: message)
                            .id(message.id)
                    }

                    if let activeSide, !liveTranscript.isEmpty {
                        LiveBubble(language: activeSide, text: liveTranscript)
                            .id("live")
                    }
                }
                .padding()
            }
            .onChange(of: messages.count) { _, _ in
                withAnimation { proxy.scrollTo(messages.last?.id, anchor: .bottom) }
            }
            .onChange(of: liveTranscript) { _, _ in
                withAnimation { proxy.scrollTo("live", anchor: .bottom) }
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}

private struct MessageBubble: View {
    let message: ConversationMessage

    var body: some View {
        let color = Theme.color(for: message.source)
        VStack(alignment: .leading, spacing: 6) {
            HStack(spacing: 6) {
                Circle().fill(color).frame(width: 10, height: 10)
                Text(message.source.displayName)
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(color)
                Spacer()
            }

            Text(message.originalText)
                .font(.title3.weight(.medium))
                .foregroundStyle(.primary)

            Divider()

            if message.isTranslating {
                HStack(spacing: 8) {
                    ProgressView()
                    Text("Translating…")
                        .font(.body)
                        .foregroundStyle(.secondary)
                }
            } else if let translated = message.translatedText {
                Text(translated)
                    .font(.title2.weight(.semibold))
                    .foregroundStyle(Theme.color(for: message.target))
            } else {
                Text("Translation unavailable")
                    .font(.body)
                    .foregroundStyle(.secondary)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding()
        .background(
            RoundedRectangle(cornerRadius: 18, style: .continuous)
                .fill(Color(.secondarySystemGroupedBackground))
        )
        .overlay(
            RoundedRectangle(cornerRadius: 18, style: .continuous)
                .stroke(color.opacity(0.35), lineWidth: 1)
        )
    }
}

private struct LiveBubble: View {
    let language: Language
    let text: String

    var body: some View {
        let color = Theme.color(for: language)
        HStack(spacing: 8) {
            Image(systemName: "waveform")
                .foregroundStyle(color)
                .symbolEffect(.variableColor.iterative)
            Text(text)
                .font(.title3)
                .foregroundStyle(.primary)
            Spacer()
        }
        .padding()
        .background(
            RoundedRectangle(cornerRadius: 18, style: .continuous)
                .fill(color.opacity(0.12))
        )
    }
}

private struct EmptyConversationHint: View {
    var body: some View {
        VStack(spacing: 12) {
            Image(systemName: "bubble.left.and.bubble.right")
                .font(.system(size: 48))
                .foregroundStyle(.secondary)
            Text("Start a conversation")
                .font(.headline)
            Text("Tap your language below and start speaking.\nThe other person will hear it in their language.")
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
        }
        .padding(.horizontal, 32)
    }
}

#Preview {
    TranscriptView(
        messages: [
            ConversationMessage(source: .english,
                                originalText: "Please clean the kitchen today.",
                                translatedText: "Por favor limpia la cocina hoy.",
                                isTranslating: false),
            ConversationMessage(source: .spanish,
                                originalText: "Sí, claro. ¿A qué hora?",
                                translatedText: "Yes, of course. What time?",
                                isTranslating: false)
        ],
        liveTranscript: "",
        activeSide: nil
    )
}
