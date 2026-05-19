import Foundation

extension Calendar {
    func startOfMonth(for date: Date) -> Date {
        let c = dateComponents([.year, .month], from: date)
        return self.date(from: c) ?? date
    }

    // Returns Mon–Sun dates for the ISO week containing `date`
    func isoWeekDates(for date: Date) -> [Date] {
        var cal = self
        cal.firstWeekday = 2  // Monday
        let comps = cal.dateComponents([.yearForWeekOfYear, .weekOfYear], from: date)
        guard let monday = cal.date(from: comps) else { return [] }
        return (0..<7).compactMap { cal.date(byAdding: .day, value: $0, to: monday) }
    }

    func isoWeekNumber(for date: Date) -> Int {
        var cal = self
        cal.firstWeekday = 2
        return cal.component(.weekOfYear, from: date)
    }

    func weekRangeString(for date: Date) -> String {
        let dates = isoWeekDates(for: date)
        guard let first = dates.first, let last = dates.last else { return "" }
        let dayFmt = DateFormatter()
        let startMonth = self.component(.month, from: first)
        let endMonth   = self.component(.month, from: last)
        if startMonth == endMonth {
            dayFmt.dateFormat = "MMM d"
            let endDay = DateFormatter()
            endDay.dateFormat = "d"
            return "\(dayFmt.string(from: first))–\(endDay.string(from: last))"
        } else {
            dayFmt.dateFormat = "MMM d"
            return "\(dayFmt.string(from: first)) – \(dayFmt.string(from: last))"
        }
    }
}

extension Date {
    var isToday: Bool { Calendar.current.isDateInToday(self) }
    var isFuture: Bool { self > Calendar.current.startOfDay(for: .now) }
}
