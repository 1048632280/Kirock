import Foundation

extension Calendar {
    static var kirock: Calendar {
        Calendar.autoupdatingCurrent
    }

    func startOfMonth(for date: Date) -> Date {
        let components = dateComponents([.year, .month], from: date)
        return self.date(from: components) ?? startOfDay(for: date)
    }

    func monthInterval(containing date: Date) -> DateInterval {
        dateInterval(of: .month, for: date) ?? DateInterval(start: startOfDay(for: date), duration: 86400)
    }

    func weekInterval(containing date: Date) -> DateInterval {
        dateInterval(of: .weekOfYear, for: date) ?? DateInterval(start: startOfDay(for: date), duration: 86400)
    }

    func date(byAddingMonths months: Int, to date: Date) -> Date {
        self.date(byAdding: .month, value: months, to: date) ?? date
    }
}

extension Date {
    var dayKey: Date {
        Calendar.kirock.startOfDay(for: self)
    }

    func isSameDay(as otherDate: Date) -> Bool {
        Calendar.kirock.isDate(self, inSameDayAs: otherDate)
    }
}
