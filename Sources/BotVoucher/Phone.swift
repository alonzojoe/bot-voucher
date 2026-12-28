import CoreGraphics

/// The phone as the bot knows it: something to look at and something to tap.
public protocol Phone {
    /// A capture of the phone's screen as it is now.
    func capture() async throws -> CGImage

    /// Taps a point given as fractions of the screen's width and height, from the top left.
    func tap(_ point: CGPoint) async throws
}
