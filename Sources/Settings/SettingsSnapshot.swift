import Foundation

/// The settings worth carrying to another Mac, saved as a small JSON file.
/// A pause, the welcome, and launch at login stay behind: they belong to this Mac.
/// Every setting is optional, so a file that names only a few changes only those.
struct SettingsSnapshot: Codable, Equatable, Sendable {
    static let appName = "RoundedCorners"
    static let currentFormat = 1

    /// Marks the file as ours, and lets a later version change the format.
    var app = appName
    var format = currentFormat

    var isEnabled: Bool?
    var radius: Double?
    var corners: String?
    var roundsTopCorners: Bool?
    var shortcutsEnabled: Bool?
    var autoClosesPopover: Bool?
    var hidesMenuBarIcon: Bool?
    /// Every shortcut by name, so the file shows the whole set.
    var shortcuts: [String: KeyCombo]?

    enum ReadError: LocalizedError, Equatable {
        case notSettings
        case newerFormat

        var errorDescription: String? {
            switch self {
            case .notSettings: return String(localized: "This file is not a RoundedCorners settings file.")
            case .newerFormat: return String(localized: "This file was made by a newer version of RoundedCorners. Update the app first.")
            }
        }
    }

    init() {}

    @MainActor
    init(_ settings: AppSettings) {
        isEnabled = settings.isEnabled
        radius = settings.radius
        corners = settings.corners.rawValue
        roundsTopCorners = settings.roundsTopCorners
        shortcutsEnabled = settings.shortcutsEnabled
        autoClosesPopover = settings.autoClosesPopover
        hidesMenuBarIcon = settings.hidesMenuBarIcon
        shortcuts = ShortcutMap.named(Dictionary(uniqueKeysWithValues: AppShortcut.allCases.map { ($0, settings.combo(for: $0)) }))
    }

    static func read(_ data: Data) throws -> SettingsSnapshot {
        guard let snapshot = try? JSONDecoder().decode(SettingsSnapshot.self, from: data),
              snapshot.app == appName else {
            throw ReadError.notSettings
        }
        guard snapshot.format <= currentFormat else {
            throw ReadError.newerFormat
        }
        return snapshot
    }

    func data() throws -> Data {
        let encoder = JSONEncoder()
        encoder.outputFormatting = [.prettyPrinted, .sortedKeys]
        return try encoder.encode(self)
    }

    /// Values out of range are pulled back in, unknown ones are skipped.
    @MainActor
    func apply(to settings: AppSettings) {
        if let isEnabled { settings.isEnabled = isEnabled }
        if let radius, radius.isFinite {
            let range = AppSettings.radiusRange
            settings.radius = min(max(radius.rounded(), range.lowerBound), range.upperBound)
        }
        if let corners, let selection = CornerSelection(rawValue: corners) {
            settings.corners = selection
        }
        if let roundsTopCorners { settings.roundsTopCorners = roundsTopCorners }
        if let shortcutsEnabled { settings.shortcutsEnabled = shortcutsEnabled }
        if let autoClosesPopover { settings.autoClosesPopover = autoClosesPopover }
        if let hidesMenuBarIcon { settings.hidesMenuBarIcon = hidesMenuBarIcon }
        if let shortcuts {
            applyShortcuts(shortcuts, to: settings)
        }
    }

    /// The shortcuts from the file go in only together, and only when they pass the
    /// same checks as recording them by hand: an edited file could hold ⌘C or the
    /// same keys twice.
    @MainActor
    private func applyShortcuts(_ named: [String: KeyCombo], to settings: AppSettings) {
        let previous = settings.customShortcuts
        for (shortcut, combo) in ShortcutMap.map(fromNamed: named) {
            settings.setCombo(combo, for: shortcut)
        }
        let allFine = AppShortcut.allCases.allSatisfy {
            ShortcutProblem.check(settings.combo(for: $0), for: $0, in: settings) == nil
        }
        if !allFine {
            settings.customShortcuts = previous
        }
    }
}
