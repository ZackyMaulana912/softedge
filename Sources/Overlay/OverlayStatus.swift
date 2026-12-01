import Observation

/// What the overlay is actually doing, so the settings can explain
/// why no corners are visible.
@MainActor
@Observable
final class OverlayStatus {
    var hasBuiltinScreen = true
    /// Whether the built-in screen has a notch. Assumed until known, so options
    /// meant for screens without one stay hidden. Kept while the lid is closed.
    var hasNotch = true
}
