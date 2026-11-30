import Carbon.HIToolbox
import Foundation
import Testing

@MainActor
struct KeyComboTests {
    private let controlOptionCommand = UInt32(controlKey | optionKey | cmdKey)

    @Test func modifiersFollowTheMenuOrder() {
        let combo = KeyCombo(keyCode: UInt32(kVK_F5), modifiers: UInt32(cmdKey | shiftKey | optionKey | controlKey))
        #expect(combo.symbols == "⌃⌥⇧⌘F5")
        #expect(combo.spoken == "Control Option Shift Command F5")
    }

    @Test func specialKeysHaveNames() {
        let combo = KeyCombo(keyCode: UInt32(kVK_LeftArrow), modifiers: UInt32(controlKey))
        #expect(combo.symbols == "⌃←")
        #expect(combo.spoken == "Control Left Arrow")
        #expect(KeyCombo(keyCode: UInt32(kVK_Space), modifiers: UInt32(optionKey)).symbols == "⌥Space")
    }

    /// Letters come from the keyboard layout, so only their form is checked.
    @Test func letterKeyIsOneCapitalLetter() {
        let symbols = KeyCombo(keyCode: UInt32(kVK_ANSI_R), modifiers: controlOptionCommand).symbols
        #expect(symbols.hasPrefix("⌃⌥⌘"))
        let key = symbols.dropFirst(3)
        #expect(key.count == 1 && key.uppercased() == key)
    }

    @Test func functionKeysAreRecognised() {
        #expect(KeyNames.isFunctionKey(UInt32(kVK_F1)))
        #expect(KeyNames.isFunctionKey(UInt32(kVK_F20)))
        #expect(!KeyNames.isFunctionKey(UInt32(kVK_ANSI_F)))
    }

    @Test func keyPressKeepsOnlyTheFourModifiers() {
        let combo = KeyCombo(keyCode: 15, modifierFlags: [.control, .option, .command, .capsLock, .function])
        #expect(combo == KeyCombo(keyCode: 15, modifiers: controlOptionCommand))
    }

    @Test func savedWithModifierNames() throws {
        let combo = KeyCombo(keyCode: 15, modifiers: controlOptionCommand)
        let encoder = JSONEncoder()
        encoder.outputFormatting = .sortedKeys
        let text = String(decoding: try encoder.encode(combo), as: UTF8.self)
        #expect(text == #"{"key":15,"modifiers":["control","option","command"]}"#)
        #expect(try JSONDecoder().decode(KeyCombo.self, from: Data(text.utf8)) == combo)
    }

    @Test func unknownModifierIsRejected() {
        let text = #"{"key": 15, "modifiers": ["hyper"]}"#
        #expect(throws: DecodingError.self) {
            try JSONDecoder().decode(KeyCombo.self, from: Data(text.utf8))
        }
    }
}
