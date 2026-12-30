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
}

/// What the bot makes of the product page of a target item.
public enum Verdict: Equatable {
    case match(Match)
    case noMatch(afterVoucherPrice: Int?, specialVoucherSaving: Int?)
}

/// Reads the product page the phone is showing and says whether it is a match for the target item.
public func verdict(for item: TargetItem, on phone: Phone, time: Time) async throws -> Verdict {
    let page = ProductPage(among: try labels(in: try await phone.capture()))
    guard item.matches(page), let price = page.afterVoucherPrice else {
        return .noMatch(afterVoucherPrice: page.afterVoucherPrice, specialVoucherSaving: page.specialVoucherSaving)
    }
    return .match(
        Match(
            item: item.item, afterVoucherPrice: price, specialVoucherSaving: page.specialVoucherSaving,
            timeLeft: page.timeLeft))
}
