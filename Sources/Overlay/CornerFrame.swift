import CoreGraphics

enum CornerFrame {
    /// The window for one corner: a square of `size` in that corner of the screen.
    /// Screen coordinates, origin at the bottom left.
    static func frame(for position: CornerPosition, size: CGFloat, in screen: CGRect) -> CGRect {
        CGRect(
            x: position.isLeft ? screen.minX : screen.maxX - size,
            y: position.isBottom ? screen.minY : screen.maxY - size,
            width: size,
            height: size
        )
    }
}
