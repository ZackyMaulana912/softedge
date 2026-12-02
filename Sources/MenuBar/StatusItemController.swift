import AppKit
import SwiftUI

@MainActor
final class StatusItemController: NSObject, NSPopoverDelegate {
    private let settings: AppSettings
    private let status: OverlayStatus
    private let shortcutStatus: ShortcutStatus
    private let updates: UpdateChecker
    private let hud: HUDWindow
    private var statusItem: NSStatusItem?
    private let popover = NSPopover()
    private let autoClose = PopoverAutoClose()

    init(
        settings: AppSettings,
        status: OverlayStatus,
        shortcutStatus: ShortcutStatus,
        updates: UpdateChecker,
        hud: HUDWindow
    ) {
        self.settings = settings
        self.status = status
        self.shortcutStatus = shortcutStatus
        self.updates = updates
        self.hud = hud
        super.init()
    }

    func install() {
        let item = NSStatusBar.system.statusItem(withLength: NSStatusItem.squareLength)
        item.button?.target = self
        item.button?.action = #selector(buttonClicked(_:))
        item.button?.sendAction(on: [.leftMouseUp, .rightMouseUp])
        statusItem = item

        let view = SettingsView(
            settings: settings,
            status: status,
            shortcutStatus: shortcutStatus,
            updates: updates,
            onQuit: { NSApp.terminate(nil) },
            onReopen: { [weak self] in self?.showSettings() }
        )
        let host = NSHostingController(rootView: view)
        host.sizingOptions = .preferredContentSize
        popover.contentViewController = host
        popover.behavior = .transient
        popover.delegate = self

        // The option can change while the popover is open, from its own switch,
        // and dismissing the welcome turns auto close on.
        observeChanges { [weak self] in
            guard let self else { return }
            let enabled = self.shouldAutoClose
            guard self.popover.isShown else { return }
            if enabled {
                self.startAutoClose()
            } else {
                self.autoClose.stop()
            }
        }

        observeChanges { [weak self] in
            guard let self else { return }
            self.updateIcon()
            self.updateVisibility()
        }
    }

    /// Opens the settings even when the menu bar icon is hidden,
    /// by showing the icon until the popover closes again.
    func showSettings() {
        guard let item = statusItem, !popover.isShown else { return }
        item.isVisible = true
        Task { @MainActor in
            await self.waitUntilButtonIsPlaced()
            self.openPopover()
        }
    }

    /// For the keyboard shortcut: close the settings when open, otherwise open them.
    func toggleSettings() {
        if popover.isShown {
            popover.performClose(nil)
        } else {
            // Unlike a reopen from Spotlight, a shortcut does not activate the app,
            // and a hidden status item only gets placed for the active app.
            NSApp.activate()
            showSettings()
        }
    }

    /// A status item that was just made visible has no position yet, then slides
    /// down into the menu bar. Anchoring the popover before it settles puts the
    /// popover in the wrong place or fails to show it at all.
    private func waitUntilButtonIsPlaced() async {
        var previous: NSRect?
        for _ in 0..<40 {
            if let window = statusItem?.button?.window, let screen = window.screen {
                let frame = window.frame
                let atTop = frame.maxY >= screen.frame.maxY - 0.5
                if atTop && frame == previous {
                    return
                }
                previous = frame
            }
            try? await Task.sleep(for: .milliseconds(25))
        }
        NSLog("RoundedCorners: menu bar button was not placed in time, showing settings anyway")
    }

    func popoverDidClose(_ notification: Notification) {
        autoClose.stop()
        shortcutStatus.recording = nil
        updateVisibility()
    }

    /// Left click opens the settings, right click (or Control click) flips the
    /// effect on or off without opening anything.
    @objc private func buttonClicked(_ sender: Any?) {
        if let event = NSApp.currentEvent,
           event.type == .rightMouseUp || event.modifierFlags.contains(.control) {
            settings.toggleCorners()
            hud.showCorners(enabled: settings.showsCorners)
            return
        }
        if popover.isShown {
            popover.performClose(sender)
        } else {
            openPopover()
        }
    }

    private func openPopover() {
        guard let button = statusItem?.button else { return }
        NSApp.activate()
        popover.show(relativeTo: button.bounds, of: button, preferredEdge: .minY)
        startAutoClose()
    }

    /// The welcome stays until it is dismissed on purpose.
    private var shouldAutoClose: Bool {
        settings.autoClosesPopover && settings.hasSeenWelcome
    }

    private func startAutoClose() {
        guard shouldAutoClose, let button = statusItem?.button else { return }
        autoClose.start(popover: popover, anchor: button)
    }

    private func updateVisibility() {
        statusItem?.isVisible = !settings.hidesMenuBarIcon || popover.isShown
    }

    private func updateIcon() {
        guard let button = statusItem?.button else { return }
        let name: String
        var description: String
        var toolTip: String

        if let until = settings.pausedUntil {
            let time = PauseSchedule.label(for: until)
            name = "pause.rectangle"
            description = String(localized: "Rounded corners paused until \(time)")
            toolTip = String(localized: "RoundedCorners: paused until \(time)\nRight-click to resume")
        } else if settings.isEnabled {
            name = "rectangle.roundedbottom"
            description = String(localized: "Rounded corners on")
            toolTip = String(localized: "RoundedCorners: on\nRight-click to turn off")
        } else {
            name = "rectangle"
            description = String(localized: "Rounded corners off")
            toolTip = String(localized: "RoundedCorners: off\nRight-click to turn on")
        }

        var newVersion: String?
        if case .available(let version, _) = updates.state {
            newVersion = version
            let note = String(localized: "Version \(version) is available.")
            description += ". " + note
            toolTip += "\n" + note
        }
        button.toolTip = toolTip

        if let image = NSImage(systemSymbolName: name, accessibilityDescription: description) {
            image.isTemplate = true
            button.image = newVersion == nil ? image : BadgedIcon.withDot(image, description: description)
            button.title = ""
        } else {
            button.image = nil
            button.title = "RC"
        }
    }
}
