import CoreGraphics
import Foundation

/// How one pass ended.
public enum PassResult: Equatable {
    /// The product page of the target item was opened and read.
    case verdict(Verdict)
    /// The target item is not named within ten screens of the top of the cart.
    case notFound
    /// The phone did not show the screen named here, so nothing more was tapped.
    case notReadable(expected: String)
}

/// The back arrow of a product page has no text to find it by. This is where it sat on a real capture.
private let backArrow = CGPoint(x: 0.08, y: 0.135)
/// Guesses until a real pass has been timed.
private let secondsToOpen = 3.0
private let secondsToScroll = 1.0
/// How far down the cart a pass looks for a target item. Scrolling a whole cart every minute is slow and
/// looks nothing like a person.
private let screensToLook = 10

/// Check Out in the cart and Buy with Voucher on a product page sit below this line, as a fraction of the
/// capture from its top. The bot never taps below it.
public let lowestTap = 0.8

private func showsCart(_ labels: [Label]) -> Bool {
    labels.contains { $0.text.hasPrefix("Shopping Cart") }
}

private func showsProductPage(_ labels: [Label]) -> Bool {
    labels.contains { ["Add to Cart", "Buy with Voucher", "Buy Now"].contains($0.text) }
}

/// One pass: from the cart to the product page of a target item and back, to see whether it is a match.
public func pass(for item: TargetItem, on phone: Phone, time: Time, alarm: Alarm) async throws -> PassResult {
    func read() async throws -> [Label] { try labels(in: try await phone.capture()) }
    // A name read down by the bottom bar counts as not showing yet, so the cart is scrolled until it is higher up.
    func name(among seen: [Label]) -> Label? { item.name(among: seen.filter { $0.center.y < lowestTap }) }

    var cart = try await read()
    if ConnectionScreen(among: cart) != nil {
        try await connect(phone, time: time)
        cart = try await read()
    }
    // A product page left open, by a match or by the user, is closed first.
    if showsProductPage(cart) {
        try await phone.tap(backArrow)
        try await time.wait(secondsToOpen)
        cart = try await read()
    }
    guard showsCart(cart) else { return .notReadable(expected: "the cart") }
    var found = name(among: cart)
    if found == nil {
        // Not on this screen, so start again from the top of the cart and go down half a screen at a time.
        try await phone.scroll(by: -Double(screensToLook))
        for step in 0...(screensToLook * 2) {
            // Every scroll is followed by a look, the last one too.
            if step > 0 { try await phone.scroll(by: 0.5) }
            try await time.wait(secondsToScroll)
            cart = try await read()
            // Whatever took the place of the cart, a verification screen for one, is not to be scrolled.
            guard showsCart(cart) else { return .notReadable(expected: "the cart") }
            found = name(among: cart)
            if found != nil { break }
        }
    }
    guard let name = found else { return .notFound }
    // The name is tapped where it was read, since its place in the cart differs from day to day.
    try await phone.tap(name.center)
    try await time.wait(secondsToOpen)
    let page = try await read()
    // The page has to name the item too, so the price of some other product is never taken for its price.
    guard showsProductPage(page), item.name(among: page) != nil else {
        return .notReadable(expected: "the product page of \(item.item)")
    }
    let verdict = try await verdict(for: item, on: phone, time: time)
    if case .match(let match) = verdict {
        // The page is left open while the alarm rings and after, so the user finds the deal on the screen.
        await alarm(match)
    } else {
        try await phone.tap(backArrow)
        try await time.wait(secondsToOpen)
        // The back arrow has no text to aim at, so the way back is confirmed by reading the cart.
        guard showsCart(try await read()) else { return .notReadable(expected: "the cart after going back") }
    }
    return .verdict(verdict)
}
