import SwiftUI

/// Buttons to save the settings to a file and load them back,
/// with a note about the last result.
struct SettingsFileRow: View {
    let settings: AppSettings
    /// The popover closes while a file dialog is open, this brings it back.
    let reopen: () -> Void

    @State private var note: String?

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            HStack {
                Text("Settings file")
                Spacer()
                Button("Export...") {
                    note = SettingsFile.export(settings) ?? note
                    reopen()
                }
                .controlSize(.small)
                .help("Save the settings to a file")
                Button("Import...") {
                    note = SettingsFile.importFile(into: settings) ?? note
                    reopen()
                }
                .controlSize(.small)
                .help("Load the settings from a file")
            }
            if let note {
                Text(note)
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
    }
}
