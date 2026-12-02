import Foundation
import Testing

struct UpdateScheduleTests {
    private let now = Date(timeIntervalSince1970: 1_800_000_000)
    private let day: TimeInterval = 24 * 60 * 60

    @Test func neverCheckedIsDue() {
        #expect(UpdateSchedule.isDue(lastCheck: nil, now: now))
    }

    @Test func checkedThisWeekIsNotDue() {
        #expect(!UpdateSchedule.isDue(lastCheck: now.addingTimeInterval(-6 * day), now: now))
    }

    @Test func aWeekLaterIsDue() {
        #expect(UpdateSchedule.isDue(lastCheck: now.addingTimeInterval(-7 * day), now: now))
    }

    @Test func clockSetBackIsDue() {
        #expect(UpdateSchedule.isDue(lastCheck: now.addingTimeInterval(day), now: now))
    }
}
