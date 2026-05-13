import SwiftUI

struct ThemePicker: View {
    @EnvironmentObject private var themeManager: ThemeManager

    var body: some View {
        SettingsSection(title: "profile.theme") {
            HStack(spacing: 12) {
                ForEach(AppAccent.allCases) { accent in
                    Button {
                        withAnimation(.kirockSpring) {
                            themeManager.accent = accent
                        }
                    } label: {
                        VStack(spacing: 10) {
                            Circle()
                                .fill(accent.gradient)
                                .frame(width: 42, height: 42)
                                .overlay(
                                    Circle()
                                        .stroke(themeManager.accent == accent ? AppColors.primaryText : Color.clear, lineWidth: 2)
                                )

                            Text(accent.localizedKey)
                                .font(.system(size: 13, weight: .semibold, design: .rounded))
                                .foregroundColor(AppColors.primaryText)
                                .lineLimit(1)
                                .minimumScaleFactor(0.8)
                        }
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 14)
                        .background(AppColors.groupedBackground)
                        .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
                    }
                    .buttonStyle(.plain)
                }
            }
        }
    }
}
