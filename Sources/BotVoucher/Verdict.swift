import Foundation

/// What the alarm tells the user about a match.
public struct Match: Equatable {
    public let item: String
    public let afterVoucherPrice: Int
    public let specialVoucherSaving: Int?
    public let timeLeft: String?

    public init(item: String, afterVoucherPrice: Int, specialVoucherSaving: Int?, timeLeft: String?) {
        self.item = item
        self.afterVoucherPrice = afterVoucherPrice
        self.specialVoucherSaving = specialVoucherSaving
        self.timeLeft = timeLeft
    }

    /// One line that a notification can carry.
    public var summary: String {
        var text = "\(item) is \(inPesos(afterVoucherPrice)) after voucher"
        if let specialVoucherSaving { text += ", saving \(inPesos(specialVoucherSaving))" }
        if let timeLeft { text += ", ends in \(timeLeft)" }
        return text + "."
    }
}

/// An amount the way Shopee writes it, such as ₱81,821.
public func inPesos(_ amount: Int) -> String {
    // A fixed locale, so the line reads the same on every Mac.
    "₱" + amount.formatted(.number.locale(Locale(identifier: "en_PH")))
}

/// What the bot makes of the product page of a target item.
public enum Verdict: Equatable {
    case match(Match)
    case noMatch(afterVoucherPrice: Int?, specialVoucherSaving: Int?)
    /// Two reads a moment apart gave different amounts, so neither is believed.
    case readsDiffer
}

/// Long enough for the page to be drawn again, short next to the 59 minutes a special voucher lasts.
private let secondsBetweenReads = 1.0

/// Reads the product page the phone is showing and says whether it is a match for the target item.
/// A digit read wrongly could turn a plain price into a match, so a match is read a second time.
public func verdict(for item: TargetItem, on phone: Phone, time: Time) async throws -> Verdict {
    let page = ProductPage(among: try labels(in: try await phone.capture()))
    guard item.matches(page), let price = page.afterVoucherPrice else {
        return .noMatch(afterVoucherPrice: page.afterVoucherPrice, specialVoucherSaving: page.specialVoucherSaving)
    }
    try await time.wait(secondsBetweenReads)
    let again = ProductPage(among: try labels(in: try await phone.capture()))
    guard again.afterVoucherPrice == price, again.specialVoucherSaving == page.specialVoucherSaving else {
        return .readsDiffer
    }
    return .match(
        Match(
            item: item.item, afterVoucherPrice: price, specialVoucherSaving: page.specialVoucherSaving,
            timeLeft: page.timeLeft))
}
