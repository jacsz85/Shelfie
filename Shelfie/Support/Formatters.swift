import Foundation

enum Formatters {
    static let polishLocale = Locale(identifier: "pl_PL")

    private static let monthFormatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.locale = polishLocale
        formatter.dateFormat = "LLLL"
        return formatter
    }()

    private static let shortMonthFormatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.locale = polishLocale
        formatter.dateFormat = "LLL"
        return formatter
    }()

    private static let backupDateFormatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "en_US_POSIX")
        formatter.dateFormat = "yyyy-MM-dd_HH-mm-ss"
        return formatter
    }()

    static func monthName(_ month: Int) -> String {
        guard (1...12).contains(month) else { return "—" }
        return monthFormatter.string(from: date(month: month)).capitalized(with: polishLocale)
    }

    static func shortMonthName(_ month: Int) -> String {
        guard (1...12).contains(month) else { return "" }
        return shortMonthFormatter.string(from: date(month: month))
    }

    static func periodLabel(year: Int, month: Int) -> String {
        if year == 0 { return "Bez daty" }
        if month == 0 { return "Rok \(year)" }
        return "\(monthName(month)) \(year)"
    }

    static func shortPeriodLabel(year: Int, month: Int) -> String {
        guard year > 0 else { return "" }
        guard month > 0 else { return String(year) }
        return "\(shortMonthName(month)) \(year)"
    }

    static func countLabel(_ count: Int) -> String {
        "\(count) \(positionWord(count))"
    }

    static func backupFileName() -> String {
        "Shelfie-\(backupDateFormatter.string(from: Date()))"
    }

    private static func positionWord(_ count: Int) -> String {
        let lastTwo = count % 100
        let last = count % 10
        if count == 1 { return "pozycja" }
        if last >= 2 && last <= 4 && !(lastTwo >= 12 && lastTwo <= 14) { return "pozycje" }
        return "pozycji"
    }

    private static func date(month: Int) -> Date {
        var components = DateComponents()
        components.year = 2000
        components.month = month
        components.day = 1
        return Calendar(identifier: .gregorian).date(from: components) ?? Date()
    }
}
