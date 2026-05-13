import SwiftUI

struct StatsCard: View {
    enum Layout {
        case wide
        case compact
    }

    let title: LocalizedStringKey
    let value: Int
    let layout: Layout
    let accent: AppAccent
    let iconName: String

    var body: some View {
        Group {
            switch layout {
            case .wide:
                wideCard
            case .compact:
                compactCard
            }
        }
        .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 8, style: .continuous)
                .stroke(AppColors.subtleStroke, lineWidth: 1)
        )
        .shadow(color: accent.color.opacity(accent.shadowOpacity), radius: 14, x: 0, y: 8)
    }

    private var wideCard: some View {
        HStack(spacing: 16) {
            iconBadge(size: 50, iconSize: 21)

            VStack(alignment: .leading, spacing: 7) {
                Text(title)
                    .font(.system(size: 13, weight: .bold, design: .rounded))
                    .foregroundColor(accent.color)
                    .lineLimit(1)

                RollingNumberText(value: value, fontSize: 42, color: AppColors.primaryText)
                    .minimumScaleFactor(0.76)
            }

            Spacer()

            VStack(alignment: .trailing, spacing: 7) {
                Capsule()
                    .fill(accent.color.opacity(0.18))
                    .frame(width: 46, height: 8)
                Capsule()
                    .fill(accent.secondaryColor.opacity(0.32))
                    .frame(width: 68, height: 8)
                Capsule()
                    .fill(accent.color.opacity(0.14))
                    .frame(width: 34, height: 8)
            }
        }
        .padding(22)
        .frame(maxWidth: .infinity, minHeight: 112)
        .background(
            ZStack(alignment: .topTrailing) {
                AppColors.groupedBackground
                accent.cardTint
                Circle()
                    .fill(accent.secondaryColor.opacity(0.10))
                    .frame(width: 132, height: 132)
                    .offset(x: 42, y: -58)
            }
        )
    }

    private var compactCard: some View {
        VStack(spacing: 10) {
            iconBadge(size: 34, iconSize: 15)

            RollingNumberText(value: value, fontSize: 29, color: AppColors.primaryText)
                .minimumScaleFactor(0.74)
                .lineLimit(1)

            Text(title)
                .font(.system(size: 12, weight: .bold, design: .rounded))
                .foregroundColor(AppColors.secondaryText)
                .lineLimit(1)
                .minimumScaleFactor(0.78)
        }
        .frame(maxWidth: .infinity)
        .frame(height: 124)
        .background(
            ZStack {
                AppColors.groupedBackground
                accent.cardTint
            }
        )
    }

    private func iconBadge(size: CGFloat, iconSize: CGFloat) -> some View {
        ZStack {
            RoundedRectangle(cornerRadius: 8, style: .continuous)
                .fill(accent.color.opacity(0.13))

            Image(systemName: iconName)
                .font(.system(size: iconSize, weight: .bold))
                .foregroundColor(accent.color)
        }
        .frame(width: size, height: size)
    }
}
