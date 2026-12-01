import CoreGraphics
import Testing

struct CornerFrameTests {
    /// A screen to the right of another one, so the origin is not zero.
    private let screen = CGRect(x: 1440, y: 0, width: 1800, height: 1169)

    @Test func eachCornerSitsInItsOwnCorner() {
        #expect(CornerFrame.frame(for: .bottomLeft, size: 43, in: screen) == CGRect(x: 1440, y: 0, width: 43, height: 43))
        #expect(CornerFrame.frame(for: .bottomRight, size: 43, in: screen) == CGRect(x: 3197, y: 0, width: 43, height: 43))
        #expect(CornerFrame.frame(for: .topLeft, size: 43, in: screen) == CGRect(x: 1440, y: 1126, width: 43, height: 43))
        #expect(CornerFrame.frame(for: .topRight, size: 43, in: screen) == CGRect(x: 3197, y: 1126, width: 43, height: 43))
    }

    @Test func framesStayInsideTheScreen() {
        for position in CornerPosition.allCases {
            #expect(screen.contains(CornerFrame.frame(for: position, size: 61, in: screen)))
        }
    }
}
