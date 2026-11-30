import AppKit
import Carbon.HIToolbox
import SwiftUI

/// One row per shortcut. Clicking the keys starts recording a new combination.
struct ShortcutList: View {
    let settings: AppSettings
    let status: ShortcutStatus

    @State private var monitor: Any?

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            ForEach(AppShortcut.allCases, id: \.self) { shortcut in
                row(shortcut)
            }
            if let problem = status.problem {
                Label(problem.message, systemImage: "exclamationmark.triangle")
                    .foregroundStyle(.secondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
            if !settings.customShortcuts.isEmpty {
                Button("Restore default shortcuts") {
                    status.recording = nil
                    settings.resetShortcuts()
                }
                .buttonStyle(.link)
            }
        }
        .font(.caption)
        .onChange(of: status.recording) { _, recording in
            if recording == nil {
                stopListening()
            } else {
                startListening()
            }
        }
        .onDisappear {
            status.recording = nil
        }
    }

    private func row(_ shortcut: AppShortcut) -> some View {
        let combo = settings.combo(for: shortcut)
        let isRecording = status.recording == shortcut
        let title = shortcut.title.prefix(1).uppercased() + shortcut.title.dropFirst()
        return HStack(spacing: 6) {
            Text(title)
                .foregroundStyle(.secondary)
                // The button below carries the same name.
                .accessibilityHidden(true)
            Spacer(minLength: 4)
            Button {
                status.recording = isRecording ? nil : shortcut
            } label: {
                if isRecording {
                    Text("Type a shortcut")
                } else {
                    Text(combo.symbols)
                        .monospaced()
                }
            }
            .buttonStyle(ChipButtonStyle(isSelected: isRecording))
            .help(isRecording ? Text("Press Escape to cancel") : Text("Click to change"))
            .accessibilityLabel(Text(verbatim: title))
            .accessibilityValue(isRecording ? Text("Type a shortcut") : Text(verbatim: combo.spoken))
        }
    }

    private func startListening() {
        // The panel can be open while another app has the keyboard, and the key
        // presses must come here instead of typing into that app. A plain
        // activate() is only a request the system may turn down, but the user
        // just clicked to record, so taking the keyboard is what they asked for.
        NSApp.activate(ignoringOtherApps: true)
        guard monitor == nil else { return }
        monitor = NSEvent.addLocalMonitorForEvents(matching: .keyDown) { event in
            MainActor.assumeIsolated { handle(event) } ? nil : event
        }
    }

    private func stopListening() {
        if let monitor {
            NSEvent.removeMonitor(monitor)
        }
        monitor = nil
    }

    /// Returns true when the key press was used for recording.
    private func handle(_ event: NSEvent) -> Bool {
        guard let shortcut = status.recording else { return false }
        let flags = event.modifierFlags.intersection(.deviceIndependentFlagsMask)
        if event.keyCode == kVK_Escape && flags.isEmpty {
            status.recording = nil
            return true
        }
        let combo = KeyCombo(keyCode: UInt32(event.keyCode), modifierFlags: flags)
        if let problem = ShortcutProblem.check(combo, for: shortcut, in: settings) {
            // Recording goes on, so the next try needs no extra click.
            status.problem = problem
            NSSound.beep()
            return true
        }
        settings.setCombo(combo, for: shortcut)
        status.recording = nil
        return true
    }
}
