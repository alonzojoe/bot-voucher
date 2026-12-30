import CoreGraphics

/// A phone that plays saved captures in order and remembers every tap and scroll, for tests and for reading a saved capture.
public final class RecordedPhone: Phone {
    private var captures: [CGImage]
    public private(set) var taps: [CGPoint] = []
    public private(set) var scrolls: [Double] = []

    public init(captures: [CGImage]) {
        precondition(!captures.isEmpty, "A recorded phone needs at least one capture.")
        self.captures = captures
    }

    /// Hands out the captures in order, then keeps showing the last one, like a screen that stopped changing.
    public func capture() async throws -> CGImage {
        captures.count > 1 ? captures.removeFirst() : captures[0]
    }

    public func tap(_ point: CGPoint) async throws {
        taps.append(point)
    }

    public func scroll(by screens: Double) async throws {
        scrolls.append(screens)
    }
}
