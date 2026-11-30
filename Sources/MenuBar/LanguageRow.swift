import SwiftUI

/// Picks the app language, with a restart button once it differs from what is showing.
struct LanguageRow: View {
    @State private var language = AppLanguage.chosen

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            HStack {
                Text("Language")
                Spacer()
                Picker("Language", selection: $language) {
                    ForEach(AppLanguage.allCases) { option in
                        Text(option.title).tag(option)
                    }
                }
                .labelsHidden()
                .controlSize(.small)
                .fixedSize()
                .onChange(of: language) { _, newValue in
                    AppLanguage.choose(newValue)
                }
            }
            if language != AppLanguage.atLaunch {
                HStack {
                    Text("Takes effect after a restart.")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                    Spacer()
                    Button("Restart", action: Relaunch.now)
                        .controlSize(.small)
                }
            }
        }
    }
}
