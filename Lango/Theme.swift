import SwiftUI

/// Centralized colors so the two speakers are always visually distinct.
/// Research on multi-speaker audio shows clear speaker separation greatly improves
/// comprehension; we lean on consistent color coding throughout the UI.
enum Theme {
    static func color(for language: Language) -> Color {
        switch language {
        case .english: return Color(red: 0.13, green: 0.45, blue: 0.92) // blue
        case .spanish: return Color(red: 0.95, green: 0.49, blue: 0.13) // orange
        }
    }

    static let background = Color(.systemGroupedBackground)
}
