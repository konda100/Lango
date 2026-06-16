import SwiftUI

/// A single large, color-coded "tap to speak" button for one side of the conversation.
struct SpeakerPanel: View {
    let language: Language
    let isActive: Bool
    let isDisabled: Bool
    let action: () -> Void

    private var color: Color { Theme.color(for: language) }

    var body: some View {
        Button(action: action) {
            VStack(spacing: 10) {
                Image(systemName: isActive ? "waveform.circle.fill" : "mic.fill")
                    .font(.system(size: 40, weight: .semibold))
                    .symbolEffect(.pulse, isActive: isActive)
                Text(language.displayName)
                    .font(.title3.weight(.bold))
                Text(isActive ? "Listening… tap to stop" : "Tap to speak")
                    .font(.caption)
                    .opacity(0.9)
            }
            .foregroundStyle(.white)
            .frame(maxWidth: .infinity)
            .frame(height: 150)
            .background(
                RoundedRectangle(cornerRadius: 24, style: .continuous)
                    .fill(color.opacity(isActive ? 1.0 : 0.85))
            )
            .overlay(
                RoundedRectangle(cornerRadius: 24, style: .continuous)
                    .stroke(.white.opacity(isActive ? 0.9 : 0), lineWidth: 3)
            )
            .scaleEffect(isActive ? 1.02 : 1.0)
            .animation(.spring(duration: 0.25), value: isActive)
        }
        .buttonStyle(.plain)
        .disabled(isDisabled)
        .opacity(isDisabled ? 0.4 : 1.0)
        .accessibilityLabel("\(language.displayName) speaker")
        .accessibilityHint(isActive ? "Tap to stop and translate" : "Tap to start speaking")
    }
}

#Preview {
    HStack {
        SpeakerPanel(language: .spanish, isActive: false, isDisabled: false) {}
        SpeakerPanel(language: .english, isActive: true, isDisabled: false) {}
    }
    .padding()
}
