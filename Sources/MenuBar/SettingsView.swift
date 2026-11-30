import SwiftUI

struct SettingsView: View {
    @Bindable var settings: AppSettings
    let status: OverlayStatus
    let onQuit: () -> Void
    let onReopen: () -> Void

    @State private var launchAtLogin = LaunchAtLogin.isEnabled
    @State private var launchMessage: String?
    @State private var launchNeedsApproval = LaunchAtLogin.needsApproval

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            if !settings.hasSeenWelcome {
                WelcomeCard(toggleKeys: settings.shortcutsEnabled ? settings.combo(for: .toggle).symbols : nil) {
                    settings.hasSeenWelcome = true
                }
            }
            CornerToggle(
                isOn: cornersBinding,
                radius: settings.radius,
                corners: settings.corners,
                subtitle: settings.pausedUntil == nil ? nil : String(localized: "Paused")
            )
            if settings.isEnabled {
                PauseRow(settings: settings)
            }
            if settings.isEnabled && !status.hasBuiltinScreen {
                Label(
                    "The MacBook screen is not detected, for example because the lid is closed. The corners come back once the screen is on.",
                    systemImage: "info.circle"
                )
                .font(.caption)
                .foregroundStyle(.secondary)
                .fixedSize(horizontal: false, vertical: true)
            }
            RadiusSection(settings: settings)
            Divider()
            optionsSection
            Divider()
            AppFooter(onQuit: onQuit)
        }
        .padding(16)
        .frame(width: 300)
        .onAppear(perform: refreshLaunchAtLogin)
    }

    private var optionsSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            SwitchRow("Open at login", isOn: launchBinding)

            if let launchMessage {
                Text(launchMessage)
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
            if launchNeedsApproval {
                Button("Open Login Items Settings") {
                    LaunchAtLogin.openSystemSettings()
                }
                .controlSize(.small)
            }

            SwitchRow("Close the panel when the pointer moves away", isOn: $settings.autoClosesPopover)

            SwitchRow("Keyboard shortcuts", isOn: $settings.shortcutsEnabled)

            if settings.shortcutsEnabled {
                VStack(alignment: .leading, spacing: 2) {
                    ForEach(AppShortcut.allCases, id: \.self) { shortcut in
                        let combo = settings.combo(for: shortcut)
                        HStack(spacing: 6) {
                            Text(combo.symbols)
                                .monospaced()
                            Text(shortcut.title)
                        }
                        .accessibilityElement(children: .ignore)
                        .accessibilityLabel(Text(verbatim: "\(combo.spoken): \(shortcut.title)"))
                        .accessibilityAddTraits(.isStaticText)
                    }
                }
                .font(.caption)
                .foregroundStyle(.secondary)
            }

            SwitchRow("Hide menu bar icon", isOn: $settings.hidesMenuBarIcon)

            if settings.hidesMenuBarIcon {
                Text(settings.shortcutsEnabled
                    ? "The icon goes away once this panel closes. Press \(settings.combo(for: .settings).symbols), or open RoundedCorners again from Spotlight, to come back here."
                    : "The icon goes away once this panel closes. Open RoundedCorners again from Spotlight or Launchpad to come back here.")
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .fixedSize(horizontal: false, vertical: true)
            }

            LanguageRow()

            SettingsFileRow(settings: settings, reopen: onReopen)
        }
    }

    /// The tile shows whether corners are on screen; tapping it while paused resumes.
    private var cornersBinding: Binding<Bool> {
        Binding(
            get: { settings.showsCorners },
            set: { _ in settings.toggleCorners() }
        )
    }

    private var launchBinding: Binding<Bool> {
        Binding(
            get: { launchAtLogin },
            set: { newValue in
                do {
                    try LaunchAtLogin.setEnabled(newValue)
                    launchMessage = nil
                } catch {
                    launchMessage = String(localized: "Could not change open at login: \(error.localizedDescription)")
                    NSLog("RoundedCorners: launch at login failed: %@", String(describing: error))
                }
                refreshLaunchAtLogin()
            }
        )
    }

    private func refreshLaunchAtLogin() {
        launchAtLogin = LaunchAtLogin.isEnabled
        launchNeedsApproval = LaunchAtLogin.needsApproval
        if launchNeedsApproval && launchMessage == nil {
            launchMessage = String(localized: "macOS needs your approval in System Settings > General > Login Items.")
        }
    }
}
