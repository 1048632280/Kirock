import SwiftUI

enum AppAccent: String, CaseIterable, Identifiable {
    case blue
    case green
    case orange

    var id: String { rawValue }

    var localizedKey: LocalizedStringKey {
        switch self {
        case .blue:
            return "theme.blue"
        case .green:
            return "theme.green"
        case .orange:
            return "theme.orange"
        }
    }

    var color: Color {
        switch self {
        case .blue:
            return Color(red: 0.16, green: 0.43, blue: 0.96)
        case .green:
            return Color(red: 0.10, green: 0.62, blue: 0.38)
        case .orange:
            return Color(red: 0.96, green: 0.45, blue: 0.16)
        }
    }

    var gradient: LinearGradient {
        switch self {
        case .blue:
            return LinearGradient(
                colors: [
                    Color(red: 0.25, green: 0.56, blue: 1.0),
                    Color(red: 0.10, green: 0.32, blue: 0.88)
                ],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
        case .green:
            return LinearGradient(
                colors: [
                    Color(red: 0.23, green: 0.78, blue: 0.50),
                    Color(red: 0.06, green: 0.48, blue: 0.31)
                ],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
        case .orange:
            return LinearGradient(
                colors: [
                    Color(red: 1.0, green: 0.62, blue: 0.28),
                    Color(red: 0.90, green: 0.28, blue: 0.12)
                ],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
        }
    }
}

enum AppAppearance: String, CaseIterable, Identifiable {
    case system
    case light
    case dark

    var id: String { rawValue }

    var localizedKey: LocalizedStringKey {
        switch self {
        case .system:
            return "appearance.system"
        case .light:
            return "appearance.light"
        case .dark:
            return "appearance.dark"
        }
    }

    var colorScheme: ColorScheme? {
        switch self {
        case .system:
            return nil
        case .light:
            return .light
        case .dark:
            return .dark
        }
    }
}

final class ThemeManager: ObservableObject {
    @Published var accent: AppAccent {
        didSet {
            UserDefaults.standard.set(accent.rawValue, forKey: Self.accentKey)
        }
    }

    @Published var appearance: AppAppearance {
        didSet {
            UserDefaults.standard.set(appearance.rawValue, forKey: Self.appearanceKey)
        }
    }

    var preferredColorScheme: ColorScheme? {
        appearance.colorScheme
    }

    init() {
        let storedAccent = UserDefaults.standard.string(forKey: Self.accentKey)
        let storedAppearance = UserDefaults.standard.string(forKey: Self.appearanceKey)
        accent = AppAccent(rawValue: storedAccent ?? "") ?? .blue
        appearance = AppAppearance(rawValue: storedAppearance ?? "") ?? .system
    }

    private static let accentKey = "selectedAccent"
    private static let appearanceKey = "selectedAppearance"
}
