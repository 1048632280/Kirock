import SwiftUI

struct ExportPanel: View {
    let isExporting: Bool
    let onExport: (ExportFormat) -> Void

    var body: some View {
        SettingsSection(title: "profile.export") {
            HStack(spacing: 12) {
                ForEach(ExportFormat.allCases) { format in
                    Button {
                        onExport(format)
                    } label: {
                        HStack(spacing: 8) {
                            Image(systemName: "square.and.arrow.up")
                            Text(format.localizedTitle)
                        }
                        .font(.system(size: 15, weight: .bold, design: .rounded))
                        .foregroundColor(AppColors.primaryText)
                        .frame(maxWidth: .infinity)
                        .frame(height: 48)
                        .background(AppColors.groupedBackground)
                        .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
                    }
                    .buttonStyle(.plain)
                    .disabled(isExporting)
                }
            }
        }
    }
}
