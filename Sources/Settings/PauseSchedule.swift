import Foundation

/// The pause lengths the settings offer, and how a pause end is shown.
enum PauseSchedule {
    static let morningHour = 6

    static func oneHour(from now: Date = .now) -> Date {
        now.addingTimeInterval(60 * 60)
    }

    /// The next 06:00, so a pause started late at night ends the next morning.
    static func nextMorning(from now: Date = .now) -> Date {
        let calendar = Calendar.current
        let today = calendar.date(bySettingHour: morningHour, minute: 0, second: 0, of: now) ?? now
        return today > now ? today : calendar.date(byAdding: .day, value: 1, to: today) ?? today
    }

    /// The language the app is showing, which can differ from the system's.
    static var appLanguage: String {
        Bundle.main.preferredLocalizations.first ?? "en"
    }

    /// "2:30 PM" or "14.30" for later today, "tomorrow 6:00 AM" or "besok 06.00" for another day.
    static func label(
        for date: Date,
        now: Date = .now,
        language: String = appLanguage,
        locale: Locale = .autoupdatingCurrent
    ) -> String {
        let time = timeText(date, language: language, locale: locale)
        return Calendar.current.isDate(date, inSameDayAs: now) ? time : String(localized: "tomorrow \(time)")
    }

    private static func timeText(_ date: Date, language: String, locale: Locale) -> String {
        guard language == "id" else {
            // The system format, so a 24-hour clock setting is respected.
            return date.formatted(Date.FormatStyle(date: .omitted, time: .shortened, locale: locale))
        }
        // Two digit hours, as Indonesian writes times: "06.00", not "6.00".
        return date.formatted(
            Date.FormatStyle(locale: Locale(identifier: "id_ID"))
                .hour(.twoDigits(amPM: .omitted))
                .minute(.twoDigits)
        )
    }
}
