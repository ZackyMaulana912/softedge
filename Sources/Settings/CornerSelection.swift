import Foundation

/// Which bottom corners get the black overlay.
enum CornerSelection: String, CaseIterable, Identifiable, Sendable {
    case both
    case left
    case right

    var id: String { rawValue }

    var title: String {
        switch self {
        case .both: return String(localized: "Both")
        case .left: return String(localized: "Left")
        case .right: return String(localized: "Right")
        }
    }

    var positions: Set<CornerPosition> {
        switch self {
        case .both: return [.bottomLeft, .bottomRight]
        case .left: return [.bottomLeft]
        case .right: return [.bottomRight]
        }
    }
}
