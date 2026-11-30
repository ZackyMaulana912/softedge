import SwiftUI

/// Short introduction shown at the top of the settings until it is dismissed.
struct WelcomeCard: View {
    /// The on/off shortcut, or nil while shortcuts are off.
    let toggleKeys: String?
    let onDismiss: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Welcome to RoundedCorners")
                .font(.system(size: 13, weight: .semibold))

            VStack(alignment: .leading, spacing: 6) {
                tip("rectangle.roundedbottom", "The bottom corners of your MacBook screen are now rounded.")
                tip("slider.horizontal.3", "Set how round they are below, the screen follows right away.")
                tip("cursorarrow.click.2", "Right-click the menu bar icon to turn them on or off.")
                if let toggleKeys {
                    tip("keyboard", "Or press \(toggleKeys) from any app.")
                }
            }
            .font(.caption)

            HStack {
                Spacer()
                Button("Got it", action: onDismiss)
                    .controlSize(.small)
                    .keyboardShortcut(.defaultAction)
            }
        }
        .padding(12)
        .background(
            RoundedRectangle(cornerRadius: 12, style: .continuous)
                .fill(Color.accentColor.opacity(0.1))
        )
        .accessibilityElement(children: .contain)
    }

    private func tip(_ symbol: String, _ text: LocalizedStringKey) -> some View {
        HStack(alignment: .firstTextBaseline, spacing: 6) {
            Image(systemName: symbol)
                .foregroundStyle(Color.accentColor)
                .frame(width: 16)
                .accessibilityHidden(true)
            Text(text)
                .fixedSize(horizontal: false, vertical: true)
        }
    }
}
