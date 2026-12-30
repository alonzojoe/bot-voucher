extension PesoRange {
    func holds(_ amount: Int) -> Bool {
        amount >= (lowest ?? .min) && amount <= (highest ?? .max)
    }
}

extension TargetItem {
    /// Whether a product page is a match for this target item: every range set for it holds.
    public func matches(_ page: ProductPage) -> Bool {
        // A page with no after-voucher price shows a plain price, and a plain price is not a deal.
        guard let price = page.afterVoucherPrice else { return false }
        return afterVoucherPrice.holds(price)
    }
}
