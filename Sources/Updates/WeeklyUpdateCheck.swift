import Foundation

/// Asks GitHub for a newer version once a week while the option is on.
/// It looks every few hours whether a week has passed, so a Mac that was
/// asleep or offline catches up soon after, without asking more than needed.
@MainActor
final class WeeklyUpdateCheck {
    private static let lookEvery: Duration = .seconds(6 * 60 * 60)

    private let settings: AppSettings
    private let updates: UpdateChecker
    private var task: Task<Void, Never>?

    init(settings: AppSettings, updates: UpdateChecker) {
        self.settings = settings
        self.updates = updates
    }

    func start() {
        observeChanges { [weak self] in
            guard let self else { return }
            if self.settings.checksForUpdatesWeekly {
                self.startLooking()
            } else {
                self.task?.cancel()
                self.task = nil
            }
        }
    }

    private func startLooking() {
        guard task == nil else { return }
        task = Task { @MainActor [weak self] in
            while !Task.isCancelled {
                await self?.checkIfDue()
                try? await Task.sleep(for: Self.lookEvery, clock: .continuous)
            }
        }
    }

    private func checkIfDue() async {
        guard UpdateSchedule.isDue(lastCheck: settings.lastUpdateCheck) else { return }
        await updates.check()
        // Only an answer counts. After a failure, the next look tries again.
        switch updates.state {
        case .upToDate, .available:
            settings.lastUpdateCheck = .now
        case .idle, .checking, .failed:
            break
        }
    }
}
