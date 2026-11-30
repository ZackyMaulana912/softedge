import Observation

/// What the settings need to know about the shortcuts beyond the saved choice.
@MainActor
@Observable
final class ShortcutStatus {
    /// The shortcut being recorded. The system wide shortcuts are off meanwhile,
    /// so pressing a combination that is already in use records it instead of running it.
    var recording: AppShortcut? {
        didSet { problem = nil }
    }

    /// Why the last key press was not taken, shown until recording ends.
    var problem: ShortcutProblem?
}
