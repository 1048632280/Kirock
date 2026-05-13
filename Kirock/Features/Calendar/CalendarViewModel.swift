import Foundation
import SwiftUI

struct CalendarDay: Identifiable, Equatable {
    let id: String
    let date: Date?
    let count: Int

    init(id: String = UUID().uuidString, date: Date?, count: Int) {
        self.id = id
        self.date = date
        self.count = count
    }

    var isPlaceholder: Bool {
        date == nil
    }
}

final class CalendarViewModel: ObservableObject {
    @Published var visibleMonth: Date
    @Published var days: [CalendarDay] = []
    @Published var selectedDate: Date?
    @Published var selectedRecords: [TapRecordItem] = []
    @Published var recordPendingDeletion: TapRecordItem?
    @Published var errorMessage: String?

    private let statisticsService: StatisticsService
    private let calendar: Calendar

    private lazy var monthFormatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.calendar = calendar
        formatter.dateFormat = "LLLL yyyy"
        return formatter
    }()

    init(
        visibleMonth: Date = Date(),
        statisticsService: StatisticsService = .shared,
        calendar: Calendar = .kirock
    ) {
        self.visibleMonth = calendar.startOfMonth(for: visibleMonth)
        self.statisticsService = statisticsService
        self.calendar = calendar
    }

    var monthTitle: String {
        monthFormatter.string(from: visibleMonth)
    }

    var weekdaySymbols: [String] {
        let symbols = DateFormatter().shortStandaloneWeekdaySymbols ?? []
        guard symbols.count == 7 else {
            return symbols
        }

        let first = calendar.firstWeekday - 1
        return Array(symbols[first..<symbols.count]) + Array(symbols[0..<first])
    }

    func refresh() {
        statisticsService.dayGroups(inMonthContaining: visibleMonth) { [weak self] groups in
            self?.buildDays(with: groups)
        }
    }

    func moveMonth(by value: Int) {
        withAnimation(.kirockSpring) {
            visibleMonth = calendar.date(byAddingMonths: value, to: visibleMonth)
        }
        refresh()
    }

    func select(_ date: Date) {
        selectedDate = date
        refreshSelectedRecords()
    }

    func refreshSelectedRecords() {
        guard let selectedDate else {
            return
        }

        statisticsService.records(on: selectedDate) { [weak self] records in
            self?.selectedRecords = records
        }
    }

    func confirmDelete(_ record: TapRecordItem) {
        recordPendingDeletion = record
    }

    func deletePendingRecord() {
        guard let record = recordPendingDeletion else {
            return
        }

        statisticsService.delete(recordID: record.id) { [weak self] result in
            guard let self else {
                return
            }

            self.recordPendingDeletion = nil
            switch result {
            case .success:
                self.refresh()
                self.refreshSelectedRecords()
            case .failure(let error):
                self.errorMessage = error.localizedDescription
            }
        }
    }

    private func buildDays(with groups: [DayRecordGroup]) {
        let counts = Dictionary(uniqueKeysWithValues: groups.map { ($0.date, $0.count) })
        let interval = calendar.monthInterval(containing: visibleMonth)
        let components = calendar.dateComponents([.day], from: interval.start, to: interval.end)
        let dayCount = components.day ?? 30
        let firstWeekday = calendar.component(.weekday, from: interval.start)
        let leading = (firstWeekday - calendar.firstWeekday + 7) % 7

        var nextDays: [CalendarDay] = (0..<leading).map { index in
            CalendarDay(id: "leading-\(index)", date: nil, count: 0)
        }

        for offset in 0..<dayCount {
            let date = calendar.date(byAdding: .day, value: offset, to: interval.start) ?? interval.start
            let day = calendar.startOfDay(for: date)
            nextDays.append(CalendarDay(id: "\(day.timeIntervalSinceReferenceDate)", date: day, count: counts[day] ?? 0))
        }

        var trailingIndex = 0
        while nextDays.count % 7 != 0 {
            nextDays.append(CalendarDay(id: "trailing-\(trailingIndex)", date: nil, count: 0))
            trailingIndex += 1
        }

        withAnimation(.kirockSoft) {
            days = nextDays
        }
    }
}
