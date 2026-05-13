import SwiftUI

struct ThemePicker: View {
    @EnvironmentObject private var themeManager: ThemeManager

    var body: some View {
        SettingsSection(title: "profile.theme") {
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 12) {
                    ForEach(AppAccent.allCases) { accent in
                        Button {
                            withAnimation(.kirockSpring) {
                                themeManager.accent = accent
                            }
                        } label: {
                            VStack(spacing: 10) {
                                ZStack {
                                    RoundedRectangle(cornerRadius: 8, style: .continuous)
                                        .fill(accent.gradient)
                                        .frame(width: 66, height: 42)

                                    Circle()
                                        .fill(accent.secondaryColor)
                                        .frame(width: 16, height: 16)
                                        .offset(x: 17, y: -10)
                                }
                                .overlay(
                                    RoundedRectangle(cornerRadius: 8, style: .continuous)
                                        .stroke(themeManager.accent == accent ? AppColors.primaryText : Color.clear, lineWidth: 2)
                                )

                                Text(accent.localizedKey)
                                    .font(.system(size: 12, weight: .semibold, design: .rounded))
                                    .foregroundColor(AppColors.primaryText)
                                    .lineLimit(1)
                                    .minimumScaleFactor(0.72)
                            }
                            .frame(width: 92)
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
}
