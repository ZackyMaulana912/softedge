import AppKit

enum BadgedIcon {
    private static let dotSize: CGFloat = 5.5
    /// Clear space around the dot, so it stays readable where it overlaps the symbol.
    private static let gap: CGFloat = 1.5

    /// The menu bar symbol with a small dot in its top right corner. It stays a
    /// template image, so it takes the menu bar color like the plain symbol.
    static func withDot(_ image: NSImage, description: String) -> NSImage {
        let size = image.size
        let badged = NSImage(size: size, flipped: false) { rect in
            image.draw(in: rect)
            let dot = NSRect(x: rect.maxX - dotSize, y: rect.maxY - dotSize, width: dotSize, height: dotSize)
            guard let context = NSGraphicsContext.current else { return true }
            context.compositingOperation = .clear
            NSBezierPath(ovalIn: dot.insetBy(dx: -gap, dy: -gap)).fill()
            context.compositingOperation = .sourceOver
            NSColor.black.setFill()
            NSBezierPath(ovalIn: dot).fill()
            return true
        }
        badged.isTemplate = true
        badged.accessibilityDescription = description
        return badged
    }
}
