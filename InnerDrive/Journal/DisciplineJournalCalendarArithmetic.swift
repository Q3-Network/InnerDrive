import Foundation

enum DisciplineJournalCalendarArithmetic {
    static func startOfDay(_ date: Date, calendar: Calendar = .current) -> Date {
        calendar.startOfDay(for: date)
    }

    static func isSameDay(_ lhs: Date, _ rhs: Date, calendar: Calendar = .current) -> Bool {
        calendar.isDate(lhs, inSameDayAs: rhs)
    }

    static func weekInterval(containing date: Date, calendar: Calendar = .current) -> DateInterval? {
        calendar.dateInterval(of: .weekOfYear, for: date)
    }

    static func combinedElapsedSeconds(accumulated: Int, runningSince: Date?, now: Date) -> Int {
        let running = runningSince.map { max(0, Int(now.timeIntervalSince($0))) } ?? 0
        return max(0, accumulated + running)
    }

    static func clockLabel(seconds: Int) -> String {
        let safe = max(0, seconds)
        return String(format: "%d:%02d", safe / 60, safe % 60)
    }

    static func dayLabel(_ date: Date) -> String {
        dayFormatter.string(from: date)
    }

    static func timeLabel(_ date: Date) -> String {
        timeFormatter.string(from: date)
    }

    static func weekdayLabel(_ date: Date) -> String {
        weekdayFormatter.string(from: date)
    }

    private static let dayFormatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.setLocalizedDateFormatFromTemplate("EEEEMMMd")
        return formatter
    }()

    private static let timeFormatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.timeStyle = .short
        formatter.dateStyle = .none
        return formatter
    }()

    private static let weekdayFormatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.setLocalizedDateFormatFromTemplate("EEEEE")
        return formatter
    }()
}
