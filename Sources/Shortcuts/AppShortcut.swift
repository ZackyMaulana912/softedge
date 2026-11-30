import Carbon.HIToolbox
import Foundation

/// System wide shortcuts. The defaults all use Control + Option + Command,
/// a combination few other apps claim, and each can be changed in the settings.
enum AppShortcut: UInt32, CaseIterable, Sendable {
    case toggle = 1
    case settings = 2
    case radiusUp = 3
    case radiusDown = 4

    static let defaultModifiers = UInt32(controlKey | optionKey | cmdKey)

    var defaultCombo: KeyCombo {
        let key: Int
        switch self {
        case .toggle: key = kVK_ANSI_R
        case .settings: key = kVK_ANSI_P
        case .radiusUp: key = kVK_ANSI_Equal
        case .radiusDown: key = kVK_ANSI_Minus
        }
        return KeyCombo(keyCode: UInt32(key), modifiers: Self.defaultModifiers)
    }

    /// The name a changed shortcut is saved under.
    var name: String {
        switch self {
        case .toggle: return "toggle"
        case .settings: return "settings"
        case .radiusUp: return "radiusUp"
        case .radiusDown: return "radiusDown"
        }
    }

    init?(name: String) {
        guard let shortcut = Self.allCases.first(where: { $0.name == name }) else { return nil }
        self = shortcut
    }

    var title: String {
        switch self {
        case .toggle: return String(localized: "turn the corners on or off")
        case .settings: return String(localized: "open or close the settings")
        case .radiusUp: return String(localized: "make the radius bigger")
        case .radiusDown: return String(localized: "make the radius smaller")
        }
    }
}
