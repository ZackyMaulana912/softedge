import AppKit

/// Quits and opens the app again, with the settings showing.
@MainActor
enum Relaunch {
    static let showSettingsArgument = "--show-settings"

    static func now() {
        let process = Process()
        process.executableURL = URL(fileURLWithPath: "/bin/sh")
        // Waits until this copy has quit, so two copies never run at once.
        process.arguments = [
            "-c",
            "while kill -0 \"$1\" 2>/dev/null; do sleep 0.1; done; /usr/bin/open \"$0\" --args \"$2\"",
            Bundle.main.bundlePath,
            String(ProcessInfo.processInfo.processIdentifier),
            showSettingsArgument,
        ]
        do {
            try process.run()
        } catch {
            NSLog("RoundedCorners: relaunch failed: %@", String(describing: error))
            return
        }
        NSApp.terminate(nil)
    }
}
