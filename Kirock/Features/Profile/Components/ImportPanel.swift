import SwiftUI

struct ImportPanel: View {
    let isImporting: Bool
    let onImport: () -> Void

    var body: some View {
        SettingsSection(title: "profile.import") {
            Button(action: onImport) {
                HStack(spacing: 10) {
                    Image(systemName: "square.and.arrow.down")
                    Text(titleKey)
                    Spacer()
                    Text("CSV/TXT")
                        .font(.system(size: 12, weight: .bold, design: .rounded))
                        .foregroundColor(AppColors.secondaryText)
                }
                .font(.system(size: 16, weight: .bold, design: .rounded))
                .foregroundColor(AppColors.primaryText)
                .padding(16)
                .background(AppColors.groupedBackground)
                .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
            }
            .buttonStyle(.plain)
            .disabled(isImporting)
        }
    }

    private var titleKey: LocalizedStringKey {
        isImporting ? "profile.importing" : "profile.import.select"
    }
}
