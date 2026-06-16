import SwiftUI

/// Shown when microphone or speech permission is denied, with a shortcut to Settings.
struct PermissionBanner: View {
    @EnvironmentObject private var permissions: PermissionsManager

    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: "exclamationmark.triangle.fill")
                .foregroundStyle(.orange)
            VStack(alignment: .leading, spacing: 2) {
                Text("Permissions needed")
                    .font(.subheadline.weight(.semibold))
                Text("Lango needs microphone and speech access to translate.")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
            Spacer()
            Button("Settings") {
                if let url = URL(string: UIApplication.openSettingsURLString) {
                    UIApplication.shared.open(url)
                }
            }
            .font(.caption.weight(.semibold))
        }
        .padding(12)
        .background(Color(.secondarySystemGroupedBackground))
        .overlay(Rectangle().frame(height: 1).foregroundStyle(Color(.separator)), alignment: .bottom)
    }
}
