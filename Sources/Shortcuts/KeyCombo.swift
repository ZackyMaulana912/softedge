import AppKit
import Carbon.HIToolbox

/// A key together with its modifier keys, in the form Carbon hot keys take.
struct KeyCombo: Hashable, Sendable {
    var keyCode: UInt32
    /// Carbon modifier flags: `controlKey`, `optionKey`, `shiftKey`, `cmdKey`.
    var modifiers: UInt32

    private struct Modifier {
        let flag: UInt32
        let symbol: String
        let name: String
    }

    /// The order macOS menus write them in.
    private static let modifierOrder = [
        Modifier(flag: UInt32(controlKey), symbol: "⌃", name: "control"),
        Modifier(flag: UInt32(optionKey), symbol: "⌥", name: "option"),
        Modifier(flag: UInt32(shiftKey), symbol: "⇧", name: "shift"),
        Modifier(flag: UInt32(cmdKey), symbol: "⌘", name: "command"),
    ]

    init(keyCode: UInt32, modifiers: UInt32) {
        self.keyCode = keyCode
        self.modifiers = modifiers
    }

    /// From a key press. Caps Lock, Fn and the like are left out.
    init(keyCode: UInt32, modifierFlags flags: NSEvent.ModifierFlags) {
        var modifiers: UInt32 = 0
        if flags.contains(.control) { modifiers |= UInt32(controlKey) }
        if flags.contains(.option) { modifiers |= UInt32(optionKey) }
        if flags.contains(.shift) { modifiers |= UInt32(shiftKey) }
        if flags.contains(.command) { modifiers |= UInt32(cmdKey) }
        self.init(keyCode: keyCode, modifiers: modifiers)
    }

    private var presentModifiers: [Modifier] {
        Self.modifierOrder.filter { modifiers & $0.flag != 0 }
    }

    /// "⌃⌥⌘R", as menus show it.
    @MainActor
    var symbols: String {
        presentModifiers.map(\.symbol).joined() + KeyNames.symbol(for: keyCode)
    }

    /// "Control Option Command R", since screen readers often skip the symbols.
    @MainActor
    var spoken: String {
        (presentModifiers.map { $0.name.capitalized } + [KeyNames.spoken(for: keyCode)]).joined(separator: " ")
    }
}

/// Written with the modifier names, so an exported settings file stays readable:
/// {"key": 15, "modifiers": ["control", "option", "command"]}
extension KeyCombo: Codable {
    private enum CodingKeys: String, CodingKey {
        case key
        case modifiers
    }

    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        keyCode = try container.decode(UInt32.self, forKey: .key)
        modifiers = 0
        for name in try container.decode([String].self, forKey: .modifiers) {
            guard let modifier = Self.modifierOrder.first(where: { $0.name == name }) else {
                throw DecodingError.dataCorruptedError(
                    forKey: .modifiers, in: container, debugDescription: "unknown modifier \(name)"
                )
            }
            modifiers |= modifier.flag
        }
    }

    func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(keyCode, forKey: .key)
        try container.encode(presentModifiers.map(\.name), forKey: .modifiers)
    }
}
