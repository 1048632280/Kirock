import SwiftUI

enum AppAccent: String, CaseIterable, Identifiable {
    case modern
    case nordic
    case chineseClassic
    case flat
    case pixel
    case japanese

    var id: String { rawValue }

    var localizedKey: LocalizedStringKey {
        switch self {
        case .modern:
            return "theme.modern"
        case .nordic:
            return "theme.nordic"
        case .chineseClassic:
            return "theme.chineseClassic"
        case .flat:
            return "theme.flat"
        case .pixel:
            return "theme.pixel"
        case .japanese:
            return "theme.japanese"
        }
    }

    var color: Color {
        switch self {
        case .modern:
            return Color(red: 0.12, green: 0.34, blue: 0.96)
        case .nordic:
            return Color(red: 0.10, green: 0.56, blue: 0.58)
        case .chineseClassic:
            return Color(red: 0.72, green: 0.13, blue: 0.10)
        case .flat:
            return Color(red: 0.00, green: 0.55, blue: 0.95)
        case .pixel:
            return Color(red: 0.38, green: 0.22, blue: 0.90)
        case .japanese:
            return Color(red: 0.17, green: 0.24, blue: 0.53)
        }
    }

    var gradient: LinearGradient {
        switch self {
        case .modern:
            return LinearGradient(
                colors: [
                    Color(red: 0.16, green: 0.39, blue: 1.0),
                    Color(red: 0.08, green: 0.13, blue: 0.26)
                ],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
        case .nordic:
            return LinearGradient(
                colors: [
                    Color(red: 0.45, green: 0.76, blue: 0.74),
                    Color(red: 0.12, green: 0.44, blue: 0.52)
                ],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
        case .chineseClassic:
            return LinearGradient(
                colors: [
                    Color(red: 0.85, green: 0.18, blue: 0.13),
                    Color(red: 0.96, green: 0.70, blue: 0.26)
                ],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
        case .flat:
            return LinearGradient(
                colors: [
                    Color(red: 0.00, green: 0.62, blue: 1.0),
                    Color(red: 1.00, green: 0.35, blue: 0.39)
                ],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
        case .pixel:
            return LinearGradient(
                colors: [
                    Color(red: 0.40, green: 0.25, blue: 0.95),
                    Color(red: 0.18, green: 0.80, blue: 0.45)
                ],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
        case .japanese:
            return LinearGradient(
                colors: [
                    Color(red: 0.20, green: 0.28, blue: 0.61),
                    Color(red: 0.91, green: 0.45, blue: 0.52)
                ],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
        }
    }

    var cardTint: Color {
        switch self {
        case .modern:
            return Color(red: 0.10, green: 0.22, blue: 0.58).opacity(0.07)
        case .nordic:
            return Color(red: 0.55, green: 0.76, blue: 0.72).opacity(0.16)
        case .chineseClassic:
            return Color(red: 0.90, green: 0.68, blue: 0.34).opacity(0.16)
        case .flat:
            return Color(red: 0.00, green: 0.62, blue: 1.0).opacity(0.12)
        case .pixel:
            return Color(red: 0.42, green: 0.23, blue: 0.90).opacity(0.12)
        case .japanese:
            return Color(red: 0.93, green: 0.62, blue: 0.68).opacity(0.14)
        }
    }

    var secondaryColor: Color {
        switch self {
        case .modern:
            return Color(red: 0.05, green: 0.09, blue: 0.16)
        case .nordic:
            return Color(red: 0.81, green: 0.49, blue: 0.30)
        case .chineseClassic:
            return Color(red: 0.90, green: 0.61, blue: 0.20)
        case .flat:
            return Color(red: 1.00, green: 0.35, blue: 0.39)
        case .pixel:
            return Color(red: 0.20, green: 0.86, blue: 0.50)
        case .japanese:
            return Color(red: 0.86, green: 0.31, blue: 0.39)
        }
    }

    var shadowOpacity: Double {
        switch self {
        case .flat, .pixel:
            return 0.03
        case .nordic, .japanese:
            return 0.06
        case .modern, .chineseClassic:
            return 0.08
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
        accent = AppAccent(rawValue: storedAccent ?? "") ?? .modern
        appearance = AppAppearance(rawValue: storedAppearance ?? "") ?? .system
    }

    private static let accentKey = "selectedTheme"
    private static let appearanceKey = "selectedAppearance"
}
