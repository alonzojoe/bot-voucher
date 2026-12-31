import CoreGraphics
import Foundation

/// How one pass ended.
public enum PassResult: Equatable {
    /// The product page of the target item was opened and read.
    case verdict(Verdict)
    /// The phone did not show the screen named here, so nothing more was tapped.
    case notReadable(expected: String)
}

/// The back arrow of a product page has no text to find it by. This is where it sat on a real capture.
private let backArrow = CGPoint(x: 0.08, y: 0.135)
/// A guess until a real pass has been timed.
private let secondsToOpen = 3.0

private func showsCart(_ labels: [Label]) -> Bool {
    labels.contains { $0.text.hasPrefix("Shopping Cart") }
}

private func showsProductPage(_ labels: [Label]) -> Bool {
    labels.contains { ["Add to Cart", "Buy with Voucher", "Buy Now"].contains($0.text) }
}

/// One pass: from the cart to the product page of a target item and back, to see whether it is a match.
public func pass(for item: TargetItem, on phone: Phone, time: Time, alarm: Alarm) async throws -> PassResult {
    func read() async throws -> [Label] { try labels(in: try await phone.capture()) }

    let cart = try await read()
    guard showsCart(cart), let name = item.name(among: cart) else { return .notReadable(expected: "the cart") }
    // The name is tapped where it was read, since its place in the cart differs from day to day.
    try await phone.tap(name.center)
    try await time.wait(secondsToOpen)
    guard showsProductPage(try await read()) else {
        return .notReadable(expected: "the product page of \(item.item)")
    }
    let verdict = try await verdict(for: item, on: phone, time: time)
    if case .match(let match) = verdict {
        // The page is left open while the alarm rings and after, so the user finds the deal on the screen.
        await alarm(match)
    } else {
        try await phone.tap(backArrow)
        try await time.wait(secondsToOpen)
    }
    return .verdict(verdict)
}
