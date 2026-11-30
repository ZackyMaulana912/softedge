import Foundation

/// Changed shortcuts by name, the way they are saved and exported.
enum ShortcutMap {
    static func named(_ map: [AppShortcut: KeyCombo]) -> [String: KeyCombo] {
        Dictionary(uniqueKeysWithValues: map.map { ($0.key.name, $0.value) })
    }

    /// Names this version does not know are skipped.
    static func map(fromNamed named: [String: KeyCombo]) -> [AppShortcut: KeyCombo] {
        var map: [AppShortcut: KeyCombo] = [:]
        for (name, combo) in named {
            if let shortcut = AppShortcut(name: name) {
                map[shortcut] = combo
            }
        }
        return map
    }

    static func data(_ map: [AppShortcut: KeyCombo]) -> Data? {
        map.isEmpty ? nil : try? JSONEncoder().encode(named(map))
    }

    /// Unreadable data means the defaults, never a crash.
    static func map(from data: Data?) -> [AppShortcut: KeyCombo] {
        guard let data, let named = try? JSONDecoder().decode([String: KeyCombo].self, from: data) else { return [:] }
        return map(fromNamed: named)
    }
}
