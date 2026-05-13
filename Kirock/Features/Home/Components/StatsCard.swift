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

    var body: some View {
        VStack(alignment: layout == .wide ? .leading : .center, spacing: 8) {
            Text(title)
                .font(.system(size: 13, weight: .semibold, design: .rounded))
                .foregroundColor(AppColors.secondaryText)
                .lineLimit(1)
                .minimumScaleFactor(0.8)

            Text("\(value)")
                .font(.system(size: layout == .wide ? 38 : 28, weight: .bold, design: .rounded))
                .foregroundColor(AppColors.primaryText)
        }
        .frame(maxWidth: .infinity, alignment: layout == .wide ? .leading : .center)
        .padding(layout == .wide ? 22 : 16)
        .background(AppColors.groupedBackground)
        .overlay(
            RoundedRectangle(cornerRadius: 8, style: .continuous)
                .stroke(AppColors.subtleStroke, lineWidth: 1)
        )
        .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
    }
}
