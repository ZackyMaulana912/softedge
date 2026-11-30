import Foundation

/// The language the app shows. "System" follows macOS, the others override it
/// for this app only, the same setting System Settings > Language & Region
/// writes for a single app. macOS reads it at launch, so a change needs a restart.
enum AppLanguage: String, CaseIterable, Identifiable {
    case system
    case english = "en"
    case indonesian = "id"

    var id: String { rawValue }

    /// Each language is named in itself, so it can be found whatever the app shows.
    var title: String {
        switch self {
        case .system: return String(localized: "Same as system")
        case .english: return "English"
        case .indonesian: return "Bahasa Indonesia"
        }
    }

    private static let key = "AppleLanguages"

    static var chosen: AppLanguage {
        // Only this app's own setting: the shared one is the system language.
        guard let domain = Bundle.main.bundleIdentifier,
              let languages = UserDefaults.standard.persistentDomain(forName: domain)?[key] as? [String],
              let first = languages.first else {
            return .system
        }
        return AppLanguage(rawValue: String(first.prefix(2))) ?? .system
    }

    /// What was in effect when the app started, which is what it shows until a restart.
    static let atLaunch = chosen

    static func choose(_ language: AppLanguage) {
        if language == .system {
            UserDefaults.standard.removeObject(forKey: key)
        } else {
            UserDefaults.standard.set([language.rawValue], forKey: key)
        }
    }
}
