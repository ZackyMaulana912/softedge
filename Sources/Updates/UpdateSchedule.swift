import Foundation

/// When the weekly check is due again.
enum UpdateSchedule {
    static let interval: TimeInterval = 7 * 24 * 60 * 60

    static func isDue(lastCheck: Date?, now: Date = .now) -> Bool {
        guard let lastCheck else { return true }
        // A clock set back makes the last check look like the future, check then too.
        return lastCheck > now || now.timeIntervalSince(lastCheck) >= interval
    }
}
