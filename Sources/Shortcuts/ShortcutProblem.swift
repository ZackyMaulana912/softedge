import Carbon.HIToolbox
import Foundation

/// Why a newly recorded combination is not taken.
enum ShortcutProblem: Equatable {
    /// Without Control or Option, a combination like ⌘C would take over a
    /// shortcut that every app relies on, in every app at once.
    case needsControlOrOption
    case usedBy(AppShortcut)

    var message: String {
        switch self {
        case .needsControlOrOption:
            return String(localized: "Include Control or Option, so it does not take over a shortcut other apps use.")
        case .usedBy(let other):
            return String(localized: "Already used to \(other.title).")
        }
    }

    /// Nil when `combo` can be used for `shortcut`. Function keys are free
    /// enough in most apps to be used alone.
    @MainActor
    static func check(_ combo: KeyCombo, for shortcut: AppShortcut, in settings: AppSettings) -> ShortcutProblem? {
        let safeModifiers = UInt32(controlKey | optionKey)
        if combo.modifiers & safeModifiers == 0 && !KeyNames.isFunctionKey(combo.keyCode) {
            return .needsControlOrOption
        }
        if let other = AppShortcut.allCases.first(where: { $0 != shortcut && settings.combo(for: $0) == combo }) {
            return .usedBy(other)
        }
        return nil
    }
}
