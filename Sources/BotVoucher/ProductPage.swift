import Foundation

/// What a product page says about its price.
public struct ProductPage: Equatable {
    /// In pesos. A page whose price is not marked After Voucher has none.
    public let afterVoucherPrice: Int?

    public init(among labels: [Label]) {
        afterVoucherPrice = labels.first { $0.text.contains("After Voucher") }.flatMap { pesos(in: $0.text) }
    }
}

/// The first amount of pesos in a text, such as ₱81,821. Vision reads the peso sign as the sign or as a letter P.
func pesos(in text: String) -> Int? {
    guard let found = text.firstMatch(of: #/[₱P] ?([0-9][0-9,]*)/#) else { return nil }
    return Int(found.1.replacing(",", with: ""))
}
