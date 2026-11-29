import AppKit
import UniformTypeIdentifiers

/// The save and open dialogs for the settings file.
@MainActor
enum SettingsFile {
    /// Returns a short note for the popover, or nil when the dialog was cancelled.
    static func export(_ settings: AppSettings) -> String? {
        let panel = NSSavePanel()
        panel.title = String(localized: "Export Settings")
        panel.message = String(localized: "Save the RoundedCorners settings to use again or to take to another Mac.")
        panel.nameFieldStringValue = String(localized: "RoundedCorners Settings.json")
        panel.allowedContentTypes = [.json]
        panel.canCreateDirectories = true
        guard panel.runModal() == .OK, let url = panel.url else { return nil }

        do {
            try SettingsSnapshot(settings).data().write(to: url, options: .atomic)
            return String(localized: "Saved to \(url.lastPathComponent).")
        } catch {
            NSLog("RoundedCorners: export failed: %@", String(describing: error))
            return String(localized: "Could not save: \(error.localizedDescription)")
        }
    }

    /// A settings file is a few hundred bytes, anything much larger is not one.
    private static let largestFile = 64 * 1024

    static func importFile(into settings: AppSettings) -> String? {
        let panel = NSOpenPanel()
        panel.title = String(localized: "Import Settings")
        panel.message = String(localized: "Choose a RoundedCorners settings file you exported before.")
        panel.allowedContentTypes = [.json]
        panel.allowsMultipleSelection = false
        panel.canChooseDirectories = false
        guard panel.runModal() == .OK, let url = panel.url else { return nil }

        do {
            let size = try url.resourceValues(forKeys: [.fileSizeKey]).fileSize ?? 0
            guard size <= largestFile else { throw SettingsSnapshot.ReadError.notSettings }
            let snapshot = try SettingsSnapshot.read(Data(contentsOf: url))
            snapshot.apply(to: settings)
            return String(localized: "Settings loaded from \(url.lastPathComponent).")
        } catch let error as SettingsSnapshot.ReadError {
            return error.localizedDescription
        } catch {
            NSLog("RoundedCorners: import failed: %@", String(describing: error))
            return String(localized: "Could not open the file: \(error.localizedDescription)")
        }
    }
}
