import CoreGraphics

/// The phone as the bot knows it: something to look at, to tap and to scroll.
public protocol Phone {
    /// A capture of the phone's screen as it is now.
    func capture() async throws -> CGImage

    /// Taps a point given as fractions of the capture's width and height, from the top left.
    /// The capture can hold a margin around the phone's screen, and the point counts it in.
    func tap(_ point: CGPoint) async throws

    /// Scrolls what the phone shows, by a number of screens. Above zero goes further down the page.
    func scroll(by screens: Double) async throws
}
