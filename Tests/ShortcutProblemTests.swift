import Carbon.HIToolbox
import Testing

@MainActor
struct ShortcutProblemTests {
    private let settings = AppSettings(store: MemoryStore())

    private func check(_ key: Int, _ modifiers: Int, for shortcut: AppShortcut = .toggle) -> ShortcutProblem? {
        ShortcutProblem.check(KeyCombo(keyCode: UInt32(key), modifiers: UInt32(modifiers)), for: shortcut, in: settings)
    }

    @Test(arguments: [
        (kVK_ANSI_C, cmdKey),
        (kVK_ANSI_A, shiftKey),
        (kVK_ANSI_A, 0),
        (kVK_ANSI_S, cmdKey | shiftKey),
    ])
    func needsControlOrOption(key: Int, modifiers: Int) {
        #expect(check(key, modifiers) == .needsControlOrOption)
    }

    @Test(arguments: [
        (kVK_ANSI_K, controlKey | optionKey),
        (kVK_ANSI_K, optionKey | cmdKey),
        (kVK_ANSI_K, controlKey),
        (kVK_F5, 0),
        (kVK_F5, cmdKey),
    ])
    func acceptsSafeCombinations(key: Int, modifiers: Int) {
        #expect(check(key, modifiers) == nil)
    }

    @Test func rejectsAnotherShortcutsCombination() {
        let settingsDefault = AppShortcut.settings.defaultCombo
        #expect(check(Int(settingsDefault.keyCode), Int(settingsDefault.modifiers)) == .usedBy(.settings))
    }

    @Test func keepingTheSameCombinationIsFine() {
        let own = AppShortcut.toggle.defaultCombo
        #expect(check(Int(own.keyCode), Int(own.modifiers), for: .toggle) == nil)
    }

    @Test func freedCombinationCanBeReused() {
        settings.setCombo(KeyCombo(keyCode: UInt32(kVK_ANSI_K), modifiers: AppShortcut.defaultModifiers), for: .settings)
        let oldSettings = AppShortcut.settings.defaultCombo
        #expect(check(Int(oldSettings.keyCode), Int(oldSettings.modifiers)) == nil)
    }
}
