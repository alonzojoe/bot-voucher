import BotVoucher
import XCTest

/// The real product page says 81,821 pesos after voucher, with a special voucher saving 1,669.
final class MatchTests: XCTestCase {
    func testAPageWhoseAfterVoucherPriceIsInsideItsRangeIsAMatch() async throws {
        let page = try await realPage()

        XCTAssertTrue(try target(#""afterVoucherPrice": {"lowest": 80000, "highest": 82000}"#).matches(page))
        XCTAssertTrue(try target(#""afterVoucherPrice": {"highest": 81821}"#).matches(page))
        XCTAssertFalse(try target(#""afterVoucherPrice": {"lowest": 70000, "highest": 78000}"#).matches(page))
        XCTAssertFalse(try target(#""afterVoucherPrice": {"lowest": 81822}"#).matches(page))
    }

    private func realPage() async throws -> ProductPage {
        let phone = RecordedPhone(captures: [try savedCapture("product-page-special-voucher")])
        return ProductPage(among: try labels(in: try await phone.capture()))
    }
}

/// A target item with the ranges given, as the config would read it.
func target(_ ranges: String, item: String = "iPhone 17 Pro Max") throws -> TargetItem {
    try Config(json: "{\"watchList\": [{\"item\": \"\(item)\", \(ranges)}]}").watchList[0]
}
