import Carbon.HIToolbox
import Foundation

/// How a key is written and spoken. Hot keys are physical key positions, so the
/// character comes from the keyboard layout in use: the key that types "Z" on a
/// German keyboard is shown as "Z", not as the "Y" it would be on a US one.
@MainActor
enum KeyNames {
    private struct Name {
        let symbol: String
        let spoken: String
    }

    private static let special: [Int: Name] = [
        kVK_Return: Name(symbol: "↩", spoken: "Return"),
        kVK_Tab: Name(symbol: "⇥", spoken: "Tab"),
        kVK_Space: Name(symbol: "Space", spoken: "Space"),
        kVK_Delete: Name(symbol: "⌫", spoken: "Delete"),
        kVK_Escape: Name(symbol: "⎋", spoken: "Escape"),
        kVK_ForwardDelete: Name(symbol: "⌦", spoken: "Forward Delete"),
        kVK_Home: Name(symbol: "↖", spoken: "Home"),
        kVK_End: Name(symbol: "↘", spoken: "End"),
        kVK_PageUp: Name(symbol: "⇞", spoken: "Page Up"),
        kVK_PageDown: Name(symbol: "⇟", spoken: "Page Down"),
        kVK_LeftArrow: Name(symbol: "←", spoken: "Left Arrow"),
        kVK_RightArrow: Name(symbol: "→", spoken: "Right Arrow"),
        kVK_UpArrow: Name(symbol: "↑", spoken: "Up Arrow"),
        kVK_DownArrow: Name(symbol: "↓", spoken: "Down Arrow"),
    ]

    nonisolated static let functionKeys: [Int: Int] = [
        kVK_F1: 1, kVK_F2: 2, kVK_F3: 3, kVK_F4: 4, kVK_F5: 5, kVK_F6: 6, kVK_F7: 7,
        kVK_F8: 8, kVK_F9: 9, kVK_F10: 10, kVK_F11: 11, kVK_F12: 12, kVK_F13: 13,
        kVK_F14: 14, kVK_F15: 15, kVK_F16: 16, kVK_F17: 17, kVK_F18: 18, kVK_F19: 19, kVK_F20: 20,
    ]

    /// Punctuation read out as words, since screen readers often skip the marks.
    private static let spokenPunctuation: [String: String] = [
        "=": "equals", "-": "minus", "+": "plus", ",": "comma", ".": "period", "/": "slash",
        ";": "semicolon", "'": "quote", "[": "left bracket", "]": "right bracket",
        "\\": "backslash", "`": "grave accent",
    ]

    nonisolated static func isFunctionKey(_ keyCode: UInt32) -> Bool {
        functionKeys[Int(keyCode)] != nil
    }

    static func symbol(for keyCode: UInt32) -> String {
        if let name = special[Int(keyCode)] { return name.symbol }
        if let number = functionKeys[Int(keyCode)] { return "F\(number)" }
        return character(for: keyCode)?.uppercased() ?? "?"
    }

    static func spoken(for keyCode: UInt32) -> String {
        if let name = special[Int(keyCode)] { return name.spoken }
        if let number = functionKeys[Int(keyCode)] { return "F\(number)" }
        guard let character = character(for: keyCode) else { return "?" }
        return spokenPunctuation[character] ?? character.uppercased()
    }

    /// What the key types without modifiers on the current layout. An ASCII
    /// capable layout is used, as menus do, so a Russian or Arabic layout still
    /// shows the Latin letters that shortcuts are usually written with.
    private static func character(for keyCode: UInt32) -> String? {
        guard let source = TISCopyCurrentASCIICapableKeyboardLayoutInputSource()?.takeRetainedValue(),
              let property = TISGetInputSourceProperty(source, kTISPropertyUnicodeKeyLayoutData) else {
            return nil
        }
        let data = Unmanaged<CFData>.fromOpaque(property).takeUnretainedValue() as Data
        return data.withUnsafeBytes { buffer -> String? in
            guard let layout = buffer.baseAddress?.assumingMemoryBound(to: UCKeyboardLayout.self) else { return nil }
            var deadKeyState: UInt32 = 0
            var characters = [UniChar](repeating: 0, count: 4)
            var length = 0
            let status = UCKeyTranslate(
                layout,
                UInt16(keyCode),
                UInt16(kUCKeyActionDisplay),
                0,
                UInt32(LMGetKbdType()),
                OptionBits(kUCKeyTranslateNoDeadKeysBit),
                &deadKeyState,
                characters.count,
                &length,
                &characters
            )
            guard status == noErr, length > 0 else { return nil }
            let text = String(utf16CodeUnits: characters, count: length)
            return text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ? nil : text
        }
    }
}
