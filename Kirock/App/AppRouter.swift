import Foundation

final class AppRouter: ObservableObject {
    enum Sheet: String, Identifiable {
        case calendar
        case profile

        var id: String { rawValue }
    }

    @Published var activeSheet: Sheet?

    func present(_ sheet: Sheet) {
        activeSheet = sheet
    }
}

enum SessionStore {
    static let hasTappedKey = "hasTappedThisSession"

    static func reset() {
        UserDefaults.standard.set(false, forKey: hasTappedKey)
    }

    static func markTapped() {
        UserDefaults.standard.set(true, forKey: hasTappedKey)
    }

    static var hasTapped: Bool {
        UserDefaults.standard.bool(forKey: hasTappedKey)
    }
}
