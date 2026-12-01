import Foundation

/// Which corners get the black overlay: left, right, or both, at the bottom
/// and, when chosen on a screen without a notch, at the top as well.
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
        positions(includingTop: false)
    }

    func positions(includingTop: Bool) -> Set<CornerPosition> {
        let sides: Set<CornerPosition>
        switch self {
        case .both: sides = [.bottomLeft, .bottomRight, .topLeft, .topRight]
        case .left: sides = [.bottomLeft, .topLeft]
        case .right: sides = [.bottomRight, .topRight]
        }
        return includingTop ? sides : sides.filter(\.isBottom)
    }
}
