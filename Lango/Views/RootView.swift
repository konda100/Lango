import SwiftUI

/// Top-level container. Hosts the tabs and owns the shared view model + stores so
/// the Translation framework's `.translationTask` modifiers (installed in
/// `ConversationView`) stay alive across tab switches.
struct RootView: View {
    @StateObject private var viewModel = ConversationViewModel()
    @StateObject private var phrasebook = PhrasebookStore()
    @StateObject private var permissions = PermissionsManager()

    var body: some View {
        TabView {
            ConversationView()
                .tabItem {
                    Label("Conversation", systemImage: "bubble.left.and.bubble.right.fill")
                }

            PhrasebookView()
                .tabItem {
                    Label("Phrasebook", systemImage: "text.book.closed.fill")
                }
        }
        .environmentObject(viewModel)
        .environmentObject(phrasebook)
        .environmentObject(permissions)
        .tint(Theme.color(for: .english))
        .task {
            permissions.refresh()
            if !permissions.allGranted {
                await permissions.requestAll()
            }
            viewModel.prepare()
        }
    }
}

#Preview {
    RootView()
}
