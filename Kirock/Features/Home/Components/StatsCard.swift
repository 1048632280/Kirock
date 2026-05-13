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
        .shadow(color: Color.black.opacity(0.05), radius: 14, x: 0, y: 8)
    }

    private var wideCard: some View {
        HStack(spacing: 16) {
            iconBadge(size: 50, iconSize: 21)

            VStack(alignment: .leading, spacing: 7) {
                Text(title)
                    .font(.system(size: 13, weight: .bold, design: .rounded))
                    .foregroundColor(accent.color)
                    .lineLimit(1)

                Text("\(value)")
                    .font(.system(size: 42, weight: .bold, design: .rounded))
                    .foregroundColor(AppColors.primaryText)
                    .minimumScaleFactor(0.76)
            }

            Spacer()

            VStack(alignment: .trailing, spacing: 7) {
                Capsule()
                    .fill(accent.color.opacity(0.18))
                    .frame(width: 46, height: 8)
                Capsule()
                    .fill(accent.color.opacity(0.32))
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
                Circle()
                    .fill(accent.color.opacity(0.12))
                    .frame(width: 132, height: 132)
                    .offset(x: 42, y: -58)
            }
        )
    }

    private var compactCard: some View {
        VStack(spacing: 10) {
            iconBadge(size: 34, iconSize: 15)

            Text("\(value)")
                .font(.system(size: 29, weight: .bold, design: .rounded))
                .foregroundColor(AppColors.primaryText)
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
        .background(AppColors.groupedBackground)
    }

    private func iconBadge(size: CGFloat, iconSize: CGFloat) -> some View {
        ZStack {
            RoundedRectangle(cornerRadius: 8, style: .continuous)
                .fill(accent.color.opacity(0.14))

            Image(systemName: iconName)
                .font(.system(size: iconSize, weight: .bold))
                .foregroundColor(accent.color)
        }
        .frame(width: size, height: size)
    }
}
