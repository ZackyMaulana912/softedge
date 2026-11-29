import SwiftUI

/// Pause buttons while the corners are on, or the pause end with a way out.
struct PauseRow: View {
    let settings: AppSettings

    var body: some View {
        HStack(spacing: 6) {
            if let until = settings.pausedUntil {
                Image(systemName: "pause.circle")
                    .foregroundStyle(.secondary)
                    .accessibilityHidden(true)
                Text("Paused until \(PauseSchedule.label(for: until))")
                    .font(.caption)
                    .foregroundStyle(.secondary)
                Spacer(minLength: 0)
                Button("Resume") {
                    settings.resume()
                }
                .buttonStyle(ChipButtonStyle(isSelected: true))
                .accessibilityLabel("Resume now")
            } else {
                Text("Pause")
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    // Each button below says "Pause" itself.
                    .accessibilityHidden(true)
                Spacer(minLength: 0)
                Button("1 hour") {
                    settings.pause(until: PauseSchedule.oneHour())
                }
                .buttonStyle(ChipButtonStyle())
                .accessibilityLabel("Pause for 1 hour")
                Button("Until morning") {
                    settings.pause(until: PauseSchedule.nextMorning())
                }
                .buttonStyle(ChipButtonStyle())
                .accessibilityLabel("Pause until \(PauseSchedule.label(for: PauseSchedule.nextMorning()))")
            }
        }
    }
}
