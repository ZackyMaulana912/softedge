import CoreGraphics
import SwiftUI

enum CornerPosition: CaseIterable {
    case bottomLeft
    case bottomRight
    case topLeft
    case topRight

    var isLeft: Bool {
        self == .bottomLeft || self == .topLeft
    }

    var isBottom: Bool {
        self == .bottomLeft || self == .bottomRight
    }
}

enum CornerPath {
    /// Path of the visible (transparent) area inside a corner window of the given size.
    /// Coordinates are AppKit style: origin at the bottom left.
    static func visibleArea(size: CGFloat, radius: CGFloat, style: CornerStyle, position: CornerPosition) -> CGPath {
        // A rounded rect much larger than the window, aligned so only one of its
        // corners falls inside the window. The shape is symmetric, so the
        // y-down convention of SwiftUI paths does not matter here.
        let span = size * 4
        let originX: CGFloat = position.isLeft ? 0 : size - span
        let originY: CGFloat = position.isBottom ? 0 : size - span
        let rect = CGRect(x: originX, y: originY, width: span, height: span)

        switch style {
        case .continuous:
            return RoundedRectangle(cornerRadius: radius, style: .continuous).path(in: rect).cgPath
        case .circular:
            return RoundedRectangle(cornerRadius: radius, style: .circular).path(in: rect).cgPath
        }
    }
}
