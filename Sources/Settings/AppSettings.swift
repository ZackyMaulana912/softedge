import Foundation
import Observation

@MainActor
@Observable
final class AppSettings {
    static let radiusRange: ClosedRange<Double> = 8...40
    static let defaultRadius: Double = 28
    static let presets = [
        RadiusPreset(name: String(localized: "Small"), radius: 18),
        RadiusPreset(name: String(localized: "Medium"), radius: defaultRadius),
        RadiusPreset(name: String(localized: "Large"), radius: 38),
    ]

    private enum Key {
        static let isEnabled = "isEnabled"
        static let radius = "radius"
        static let hidesMenuBarIcon = "hidesMenuBarIcon"
        static let shortcutsEnabled = "shortcutsEnabled"
        static let pausedUntil = "pausedUntil"
        static let corners = "corners"
        static let autoClosesPopover = "autoClosesPopover"
        static let hasSeenWelcome = "hasSeenWelcome"
        static let shortcuts = "shortcuts"
        static let roundsTopCorners = "roundsTopCorners"
        static let checksForUpdatesWeekly = "checksForUpdatesWeekly"
        static let lastUpdateCheck = "lastUpdateCheck"
    }

    var isEnabled: Bool {
        didSet { store.set(isEnabled, forKey: Key.isEnabled) }
    }

    var radius: Double {
        didSet { store.set(radius, forKey: Key.radius) }
    }

    var hidesMenuBarIcon: Bool {
        didSet { store.set(hidesMenuBarIcon, forKey: Key.hidesMenuBarIcon) }
    }

    /// While set, the corners stay hidden even though the effect is on.
    /// Cleared by `PauseTimer` once the time has passed.
    var pausedUntil: Date? {
        didSet { store.set(pausedUntil, forKey: Key.pausedUntil) }
    }

    /// Whether the corners should be on screen right now.
    var showsCorners: Bool {
        isEnabled && pausedUntil == nil
    }

    var corners: CornerSelection {
        didSet { store.set(corners.rawValue, forKey: Key.corners) }
    }

    /// Also round the top corners. Only used on a screen without a notch,
    /// whose top corners are square.
    var roundsTopCorners: Bool {
        didSet { store.set(roundsTopCorners, forKey: Key.roundsTopCorners) }
    }

    /// Ask GitHub for a newer version once a week. Off until chosen, since it
    /// contacts the internet without being asked each time.
    var checksForUpdatesWeekly: Bool {
        didSet { store.set(checksForUpdatesWeekly, forKey: Key.checksForUpdatesWeekly) }
    }

    /// When the weekly check last got an answer from GitHub.
    var lastUpdateCheck: Date? {
        didSet { store.set(lastUpdateCheck, forKey: Key.lastUpdateCheck) }
    }

    /// Close the settings popover once the pointer stays away for a moment.
    var autoClosesPopover: Bool {
        didSet { store.set(autoClosesPopover, forKey: Key.autoClosesPopover) }
    }

    var shortcutsEnabled: Bool {
        didSet { store.set(shortcutsEnabled, forKey: Key.shortcutsEnabled) }
    }

    /// Only the shortcuts the user changed, the others keep their default.
    var customShortcuts: [AppShortcut: KeyCombo] {
        didSet { store.set(ShortcutMap.data(customShortcuts), forKey: Key.shortcuts) }
    }

    /// False until the welcome card in the settings has been dismissed once.
    var hasSeenWelcome: Bool {
        didSet { store.set(hasSeenWelcome, forKey: Key.hasSeenWelcome) }
    }

    @ObservationIgnored private let store: SettingsStore

    init(store: SettingsStore = UserDefaults.standard) {
        self.store = store
        isEnabled = store.object(forKey: Key.isEnabled) as? Bool ?? true
        radius = (store.object(forKey: Key.radius) as? Double ?? Self.defaultRadius).clamped(to: Self.radiusRange)
        hidesMenuBarIcon = store.object(forKey: Key.hidesMenuBarIcon) as? Bool ?? false
        shortcutsEnabled = store.object(forKey: Key.shortcutsEnabled) as? Bool ?? true
        autoClosesPopover = store.object(forKey: Key.autoClosesPopover) as? Bool ?? true
        hasSeenWelcome = store.object(forKey: Key.hasSeenWelcome) as? Bool ?? false
        corners = (store.object(forKey: Key.corners) as? String).flatMap(CornerSelection.init(rawValue:)) ?? .both
        customShortcuts = ShortcutMap.map(from: store.object(forKey: Key.shortcuts) as? Data)
        roundsTopCorners = store.object(forKey: Key.roundsTopCorners) as? Bool ?? false
        checksForUpdatesWeekly = store.object(forKey: Key.checksForUpdatesWeekly) as? Bool ?? false
        lastUpdateCheck = store.object(forKey: Key.lastUpdateCheck) as? Date
        if let date = store.object(forKey: Key.pausedUntil) as? Date, date > .now {
            pausedUntil = date
        } else {
            pausedUntil = nil
        }
    }

    /// The corners to draw on a screen with or without a notch.
    func cornerPositions(screenHasNotch: Bool) -> Set<CornerPosition> {
        corners.positions(includingTop: roundsTopCorners && !screenHasNotch)
    }

    func combo(for shortcut: AppShortcut) -> KeyCombo {
        customShortcuts[shortcut] ?? shortcut.defaultCombo
    }

    /// Choosing the default again forgets the change.
    func setCombo(_ combo: KeyCombo, for shortcut: AppShortcut) {
        customShortcuts[shortcut] = combo == shortcut.defaultCombo ? nil : combo
    }

    func resetShortcuts() {
        customShortcuts = [:]
    }

    func pause(until date: Date) {
        isEnabled = true
        pausedUntil = date
    }

    func resume() {
        pausedUntil = nil
    }

    /// One action for every on/off control: ends a pause if there is one,
    /// otherwise flips the effect.
    func toggleCorners() {
        if pausedUntil != nil {
            pausedUntil = nil
            isEnabled = true
        } else {
            isEnabled.toggle()
        }
    }
}

private extension Double {
    func clamped(to range: ClosedRange<Double>) -> Double {
        Swift.min(Swift.max(self, range.lowerBound), range.upperBound)
    }
}
