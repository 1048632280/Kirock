import SwiftUI

struct DangerPanel: View {
    let onClear: () -> Void

    var body: some View {
        SettingsSection(title: "profile.danger") {
            Button(action: onClear) {
                HStack(spacing: 10) {
                    Image(systemName: "exclamationmark.triangle")
                    Text("profile.clear")
                    Spacer()
                    Image(systemName: "trash")
                }
                .font(.system(size: 16, weight: .bold, design: .rounded))
                .foregroundColor(.red)
                .padding(16)
                .background(Color.red.opacity(0.10))
                .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
            }
            .buttonStyle(.plain)
        }
    }
}
