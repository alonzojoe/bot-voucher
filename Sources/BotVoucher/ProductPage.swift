import Foundation

/// What a product page says about its price.
public struct ProductPage: Equatable {
    /// In pesos. A page whose price is not marked After Voucher has none.
    public let afterVoucherPrice: Int?
    /// In pesos, as the banner of a special voucher gives it.
    public let specialVoucherSaving: Int?
    /// How long the voucher has left, in the page's own words, such as 1 Hour.
    public let timeLeft: String?

    public init(among labels: [Label]) {
        afterVoucherPrice = labels.first { $0.text.contains("After Voucher") }.flatMap { pesos(in: $0.text) }
        specialVoucherSaving = labels.first { $0.text.contains("Special") && $0.text.contains("saving") }
            .flatMap { pesos(in: $0.text) }
        timeLeft = labels.lazy.compactMap { $0.text.firstMatch(of: #/Ends in (.+)$/#) }.first.map { String($0.1) }
    }
}

/// The first amount of pesos in a text, such as ₱81,821, or ₱1.669K for 1,669.
/// Vision reads the peso sign as the sign or as a letter P.
func pesos(in text: String) -> Int? {
    guard let found = text.firstMatch(of: #/[₱P] ?([0-9][0-9,]*(?:\.[0-9]+)?)(K)?/#),
        let amount = Decimal(string: String(found.1.replacing(",", with: "")))
    else { return nil }
    return NSDecimalNumber(decimal: found.2 == nil ? amount : amount * 1000).intValue
}
