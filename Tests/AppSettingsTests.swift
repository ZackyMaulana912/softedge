import Foundation
import Testing

@MainActor
struct AppSettingsTests {
    private func withStore(_ body: (MemoryStore) throws -> Void) rethrows {
        try body(MemoryStore())
    }

    @Test func freshInstallUsesDefaults() {
        withStore { store in
            let settings = AppSettings(store: store)
            #expect(settings.isEnabled)
            #expect(settings.radius == AppSettings.defaultRadius)
            #expect(settings.corners == .both)
            #expect(settings.shortcutsEnabled)
            #expect(settings.autoClosesPopover)
            #expect(!settings.hidesMenuBarIcon)
            #expect(!settings.hasSeenWelcome)
            #expect(settings.pausedUntil == nil)
            #expect(settings.showsCorners)
        }
    }

    @Test func changesSurviveARestart() {
        withStore { store in
            let first = AppSettings(store: store)
            first.radius = 20
            first.corners = .left
            first.hasSeenWelcome = true
            first.shortcutsEnabled = false

            let second = AppSettings(store: store)
            #expect(second.radius == 20)
            #expect(second.corners == .left)
            #expect(second.hasSeenWelcome)
            #expect(!second.shortcutsEnabled)
        }
    }

    @Test(arguments: [(100.0, 40.0), (2, 8), (-5, 8), (17, 17)])
    func storedRadiusIsKeptInRange(stored: Double, expected: Double) {
        withStore { store in
            store.values["radius"] = stored
            #expect(AppSettings(store: store).radius == expected)
        }
    }

    @Test func unknownCornerChoiceFallsBackToBoth() {
        withStore { store in
            store.values["corners"] = "top"
            #expect(AppSettings(store: store).corners == .both)
        }
    }

    @Test func pauseThatEndedWhileQuitIsDropped() {
        withStore { store in
            store.values["pausedUntil"] = Date.now.addingTimeInterval(-60)
            #expect(AppSettings(store: store).pausedUntil == nil)
        }
    }

    @Test func pauseStillRunningIsKept() {
        withStore { store in
            let end = Date.now.addingTimeInterval(600)
            store.values["pausedUntil"] = end
            let settings = AppSettings(store: store)
            #expect(settings.pausedUntil == end)
            #expect(!settings.showsCorners)
        }
    }

    @Test func weeklyUpdateCheckIsOffUntilChosen() {
        withStore { store in
            let settings = AppSettings(store: store)
            #expect(!settings.checksForUpdatesWeekly)
            #expect(settings.lastUpdateCheck == nil)

            let checked = Date(timeIntervalSince1970: 1_800_000_000)
            settings.checksForUpdatesWeekly = true
            settings.lastUpdateCheck = checked

            let second = AppSettings(store: store)
            #expect(second.checksForUpdatesWeekly)
            #expect(second.lastUpdateCheck == checked)
        }
    }

    @Test func topCornersAreOffUntilChosen() {
        withStore { store in
            let settings = AppSettings(store: store)
            #expect(!settings.roundsTopCorners)
            #expect(settings.cornerPositions(screenHasNotch: false) == [.bottomLeft, .bottomRight])

            settings.roundsTopCorners = true
            #expect(AppSettings(store: store).roundsTopCorners)
        }
    }

    @Test func topCornersOnlyWithoutANotch() {
        let settings = AppSettings(store: MemoryStore())
        settings.roundsTopCorners = true
        settings.corners = .left
        #expect(settings.cornerPositions(screenHasNotch: false) == [.bottomLeft, .topLeft])
        #expect(settings.cornerPositions(screenHasNotch: true) == [.bottomLeft])
    }

    @Test func shortcutsStartAtTheirDefaults() {
        let settings = AppSettings(store: MemoryStore())
        for shortcut in AppShortcut.allCases {
            #expect(settings.combo(for: shortcut) == shortcut.defaultCombo)
        }
    }

    @Test func changedShortcutSurvivesARestart() {
        withStore { store in
            let combo = KeyCombo(keyCode: 5, modifiers: AppShortcut.defaultModifiers)
            AppSettings(store: store).setCombo(combo, for: .toggle)

            let second = AppSettings(store: store)
            #expect(second.combo(for: .toggle) == combo)
            #expect(second.combo(for: .settings) == AppShortcut.settings.defaultCombo)
        }
    }

    @Test func choosingTheDefaultAgainForgetsTheChange() {
        let settings = AppSettings(store: MemoryStore())
        settings.setCombo(KeyCombo(keyCode: 5, modifiers: AppShortcut.defaultModifiers), for: .toggle)
        settings.setCombo(AppShortcut.toggle.defaultCombo, for: .toggle)
        #expect(settings.customShortcuts.isEmpty)
    }

    @Test func resetBringsBackEveryDefault() {
        withStore { store in
            let settings = AppSettings(store: store)
            settings.setCombo(KeyCombo(keyCode: 5, modifiers: AppShortcut.defaultModifiers), for: .toggle)
            settings.setCombo(KeyCombo(keyCode: 6, modifiers: AppShortcut.defaultModifiers), for: .radiusUp)
            settings.resetShortcuts()

            #expect(AppSettings(store: store).customShortcuts.isEmpty)
            #expect(store.values["shortcuts"] == nil)
        }
    }

    @Test(arguments: [
        Data("rusak".utf8),
        Data(#"{"toggle": {"key": 5, "modifiers": ["hyper"]}}"#.utf8),
    ])
    func unreadableShortcutsFallBackToDefaults(data: Data) {
        withStore { store in
            store.values["shortcuts"] = data
            #expect(AppSettings(store: store).customShortcuts.isEmpty)
        }
    }

    @Test func unknownShortcutNameIsSkipped() {
        withStore { store in
            store.values["shortcuts"] = Data(#"{"zoom": {"key": 5, "modifiers": ["control"]}, "settings": {"key": 5, "modifiers": ["option"]}}"#.utf8)
            let settings = AppSettings(store: store)
            #expect(settings.customShortcuts.count == 1)
            #expect(settings.combo(for: .settings).keyCode == 5)
        }
    }

    @Test func pausingTurnsTheEffectOn() {
        withStore { store in
            let settings = AppSettings(store: store)
            settings.isEnabled = false
            settings.pause(until: .now.addingTimeInterval(600))
            #expect(settings.isEnabled)
            #expect(!settings.showsCorners)
        }
    }

    @Test func toggleWhilePausedResumes() {
        withStore { store in
            let settings = AppSettings(store: store)
            settings.pause(until: .now.addingTimeInterval(600))
            settings.toggleCorners()
            #expect(settings.pausedUntil == nil)
            #expect(settings.isEnabled)
            #expect(settings.showsCorners)
        }
    }

    @Test func toggleFlipsOnAndOff() {
        withStore { store in
            let settings = AppSettings(store: store)
            settings.toggleCorners()
            #expect(!settings.showsCorners)
            settings.toggleCorners()
            #expect(settings.showsCorners)
        }
    }
}
