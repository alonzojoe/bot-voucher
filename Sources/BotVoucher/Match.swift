import Foundation

extension PesoRange {
    func holds(_ amount: Int) -> Bool {
        amount >= (lowest ?? .min) && amount <= (highest ?? .max)
    }
}

extension TargetItem {
    /// Where this target item is named on a screen.
    public func name(among labels: [Label]) -> Label? {
        // Of several names that hold the words, the shortest is the closest: iPhone 18 Pro, not iPhone 18 Pro Max.
        labels.filter { $0.text.localizedCaseInsensitiveContains(item) }.min { $0.text.count < $1.text.count }
    }

    /// Whether a product page is a match for this target item: every range set for it holds.
    public func matches(_ page: ProductPage) -> Bool {
        // A page with no after-voucher price shows a plain price, and a plain price is not a deal.
        guard let price = page.afterVoucherPrice, afterVoucherPrice.holds(price) else { return false }
        guard let wanted = specialVoucherSaving else { return true }
        return page.specialVoucherSaving.map(wanted.holds) ?? false
    }
}
