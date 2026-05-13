import SwiftUI

struct CalendarCell: View {
    let day: CalendarDay
    let accent: AppAccent
    let isToday: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            VStack(spacing: 5) {
                Text(dayNumber)
                    .font(.system(size: 16, weight: isToday ? .bold : .semibold, design: .rounded))
                    .foregroundColor(textColor)
                    .frame(width: 34, height: 34)
                    .background(todayBackground)
                    .clipShape(Circle())

                RecordDot(isVisible: day.count > 0, accent: accent)
            }
            .frame(maxWidth: .infinity)
            .frame(height: 54)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .disabled(day.isPlaceholder)
    }

    private var dayNumber: String {
        guard let date = day.date else {
            return ""
        }

        return "\(Calendar.kirock.component(.day, from: date))"
    }

    private var textColor: Color {
        if day.isPlaceholder {
            return .clear
        }

        return isToday ? .white : AppColors.primaryText
    }

    @ViewBuilder
    private var todayBackground: some View {
        if isToday {
            accent.color
        } else {
            Color.clear
        }
    }
}
