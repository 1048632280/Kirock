import SwiftUI

struct AppearancePicker: View {
    @EnvironmentObject private var themeManager: ThemeManager

    var body: some View {
        SettingsSection(title: "profile.appearance") {
            Picker("profile.appearance", selection: Binding(
                get: { themeManager.appearance },
                set: { themeManager.appearance = $0 }
            )) {
                ForEach(AppAppearance.allCases) { appearance in
                    Text(appearance.localizedKey).tag(appearance)
                }
            }
            .pickerStyle(.segmented)
        }
    }
}
