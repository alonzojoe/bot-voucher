import CoreGraphics

/// A phone that plays saved captures in order and remembers every tap, for tests and for reading a saved capture.
public final class RecordedPhone: Phone {
    private var captures: [CGImage]
    public private(set) var taps: [CGPoint] = []

    public init(captures: [CGImage]) {
        self.captures = captures
    }

    /// Hands out the captures in order, then keeps showing the last one, like a screen that stopped changing.
    public func capture() async throws -> CGImage {
        guard let next = captures.first else { throw PhoneError.mirroringNotOpen }
        if captures.count > 1 { captures.removeFirst() }
        return next
    }

    public func tap(_ point: CGPoint) async throws {
        taps.append(point)
    }
}
