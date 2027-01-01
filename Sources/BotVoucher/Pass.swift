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
/// How often the bot looks at the phone while it waits for a screen, and when it gives up on it.
/// These four are guesses until a real pass has been timed.
private let secondsBetweenLooks = 0.5
private let secondsToGiveUp = 10.0
/// A price can show up after its page does, so a page that shows is given this long before it is read.
private let secondsForAmountsToShow = 2.5
private let secondsToScroll = 1.0
/// How far down the cart a pass looks for a target item. Scrolling a whole cart every minute is slow and
/// looks nothing like a person.
let screensToLook = 10

/// Check Out in the cart and Buy with Voucher on a product page sit below this line, as a fraction of the
/// capture from its top. The bot never taps below it.
public let lowestTap = 0.8

private func showsCart(_ labels: [Label]) -> Bool {
    labels.contains { $0.text.hasPrefix("Shopping Cart") }
}

private func showsProductPage(_ labels: [Label]) -> Bool {
    labels.contains { ["Add to Cart", "Buy with Voucher", "Buy Now"].contains($0.text) }
}

/// The place of each target item in the cart: how many screens down from the top it was last found.
/// A run keeps one, so that a pass can go straight there instead of walking down the cart again.
public final class CartPlaces {
    public var screensDown: [String: Double] = [:]

    public init() {}
}

/// Looks at the phone until it shows what is waited for, or until it is time to give up. What was seen last
/// is handed back either way, for the caller to judge.
private func look(at phone: Phone, time: Time, until shows: ([Label]) -> Bool) async throws -> [Label] {
    var waited = 0.0
    while true {
        try await time.wait(secondsBetweenLooks)
        waited += secondsBetweenLooks
        let seen = try labels(in: try await phone.capture())
        if shows(seen) || waited >= secondsToGiveUp { return seen }
    }
}

/// One pass: from the cart to the product page of a target item and back, to see whether it is a match.
public func pass(
    for item: TargetItem, on phone: Phone, time: Time, alarm: Alarm, remembering places: CartPlaces? = nil,
    say: (String) -> Void = { _ in }
) async throws -> PassResult {
    func read() async throws -> [Label] { try labels(in: try await phone.capture()) }
    // A name read down by the bottom bar counts as not showing yet, so the cart is scrolled until it is higher up.
    func name(among seen: [Label]) -> Label? { item.name(among: seen.filter { $0.center.y < lowestTap }) }

    var cart = try await read()
    if ConnectionScreen(among: cart) != nil {
        try await connect(phone, time: time, say: say)
        cart = try await read()
    }
    // A product page left open, by a match or by the user, is closed first.
    if showsProductPage(cart) {
        try await phone.tap(backArrow)
        cart = try await look(at: phone, time: time, until: showsCart)
    }
    guard showsCart(cart) else { return .notReadable(expected: "the cart") }
    var found = name(among: cart)
    // A place at the very top is where the walk starts anyway.
    if found == nil, let place = places?.screensDown[item.item], place > 0 {
        // Not on this screen, but it was found before. Its place is tried first, in one scroll from the top.
        try await phone.scroll(by: -Double(screensToLook))
        try await phone.scroll(by: place)
        try await time.wait(secondsToScroll)
        cart = try await read()
        guard showsCart(cart) else { return .notReadable(expected: "the cart") }
        found = name(among: cart)
        // A place that no longer holds the item is forgotten. The walk remembers the new one if there is one.
        if found == nil { places?.screensDown[item.item] = nil }
    }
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
            if found != nil {
                places?.screensDown[item.item] = Double(step) * 0.5
                break
            }
        }
    }
    guard let name = found else { return .notFound }
    // The name is tapped where it was read, since its place in the cart differs from day to day.
    try await phone.tap(name.center)
    // The page has to name the item too, so the price of some other product is never taken for its price.
    func showsItsPage(_ seen: [Label]) -> Bool { showsProductPage(seen) && item.name(among: seen) != nil }
    guard showsItsPage(try await look(at: phone, time: time, until: showsItsPage)) else {
        return .notReadable(expected: "the product page of \(item.item)")
    }
    try await time.wait(secondsForAmountsToShow)
    // Something may have covered the page while its amounts were waited for, so it is looked at once more
    // right before it is read. A screen the bot does not know is neither judged nor tapped.
    guard showsItsPage(try await read()) else { return .notReadable(expected: "the product page of \(item.item)") }
    let verdict = try await verdict(for: item, on: phone, time: time)
    if case .match(let match) = verdict {
        // The page is left open while the alarm rings and after, so the user finds the deal on the screen.
        await alarm(match)
    } else {
        try await phone.tap(backArrow)
        // The back arrow has no text to aim at, so the way back is confirmed by reading the cart.
        guard showsCart(try await look(at: phone, time: time, until: showsCart)) else {
            return .notReadable(expected: "the cart after going back")
        }
    }
    return .verdict(verdict)
}
