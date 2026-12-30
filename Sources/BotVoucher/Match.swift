extension PesoRange {
    func holds(_ amount: Int) -> Bool {
        amount >= (lowest ?? .min) && amount <= (highest ?? .max)
    }
}

extension TargetItem {
    /// Whether a product page is a match for this target item: every range set for it holds.
    public func matches(_ page: ProductPage) -> Bool {
        // A page with no after-voucher price shows a plain price, and a plain price is not a deal.
        guard let price = page.afterVoucherPrice, afterVoucherPrice.holds(price) else { return false }
        guard let wanted = specialVoucherSaving else { return true }
        return page.specialVoucherSaving.map(wanted.holds) ?? false
    }
}
