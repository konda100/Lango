import SwiftUI
import Translation

/// The main in-person conversation screen.
///
/// Layout (portrait): transcript at the top, two big color-coded "speak" buttons at
/// the bottom — blue English on one side, orange Spanish on the other. Either person
/// taps their side, speaks, then taps again; the app speaks the translation aloud and
/// shows large subtitles for both.
struct ConversationView: View {
    @EnvironmentObject private var viewModel: ConversationViewModel
    @EnvironmentObject private var permissions: PermissionsManager

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                if permissions.anyDenied {
                    PermissionBanner()
                }

                TranscriptView(messages: viewModel.messages,
                               liveTranscript: viewModel.liveTranscript,
                               activeSide: viewModel.activeSide)

                if let error = viewModel.errorMessage {
                    Text(error)
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal)
                        .padding(.bottom, 4)
                }

                speakControls
            }
            .background(Theme.background)
            .navigationTitle("Lango")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        viewModel.clearTranscript()
                    } label: {
                        Image(systemName: "trash")
                    }
                    .disabled(viewModel.messages.isEmpty)
                    .accessibilityLabel("Clear conversation")
                }
            }
        }
        // Keep both translation directions warm for the lifetime of the screen.
        .translationTask(viewModel.translationManager.enToEsConfiguration) { session in
            for await request in viewModel.translationManager.enToEsStream {
                let result = try? await session.translate(request.text).targetText
                request.continuation.resume(returning: result)
            }
        }
        .translationTask(viewModel.translationManager.esToEnConfiguration) { session in
            for await request in viewModel.translationManager.esToEnStream {
                let result = try? await session.translate(request.text).targetText
                request.continuation.resume(returning: result)
            }
        }
    }

    private var speakControls: some View {
        HStack(spacing: 12) {
            SpeakerPanel(language: .spanish,
                         isActive: viewModel.activeSide == .spanish,
                         isDisabled: disabled(for: .spanish)) {
                viewModel.toggle(side: .spanish)
            }
            SpeakerPanel(language: .english,
                         isActive: viewModel.activeSide == .english,
                         isDisabled: disabled(for: .english)) {
                viewModel.toggle(side: .english)
            }
        }
        .padding(.horizontal)
        .padding(.top, 8)
        .padding(.bottom, 12)
    }

    private func disabled(for side: Language) -> Bool {
        if !permissions.allGranted { return true }
        // While one side is recording, the other side is disabled to avoid cross-talk.
        if let active = viewModel.activeSide, active != side { return true }
        return false
    }
}

#Preview {
    ConversationView()
        .environmentObject(ConversationViewModel())
        .environmentObject(PermissionsManager())
}
