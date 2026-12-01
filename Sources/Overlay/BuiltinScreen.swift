import AppKit

enum BuiltinScreen {
    /// Pretends the built-in screen has no notch, to try the top corners on a
    /// notched Mac: defaults write com.zackymaulana.roundedcorners simulateNoNotch -bool YES
    static let simulateNoNotchKey = "simulateNoNotch"

    @MainActor
    static func find() -> NSScreen? {
        NSScreen.screens.first { screen in
            let key = NSDeviceDescriptionKey("NSScreenNumber")
            guard let number = screen.deviceDescription[key] as? NSNumber else { return false }
            return CGDisplayIsBuiltin(CGDirectDisplayID(number.uint32Value)) != 0
        }
    }

    /// A notched screen already has rounded top corners in the glass, and
    /// macOS keeps the menu bar clear of the notch with a top safe area.
    @MainActor
    static func hasNotch(_ screen: NSScreen) -> Bool {
        if UserDefaults.standard.bool(forKey: simulateNoNotchKey) {
            return false
        }
        return screen.safeAreaInsets.top > 0
    }
}
