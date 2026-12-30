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

    func testTheSavingOfTheSpecialVoucherMustBeInsideItsRangeToo() async throws {
        let page = try await realPage()
        let price = #""afterVoucherPrice": {"highest": 82000}"#

        XCTAssertTrue(try target("\(price), \"specialVoucherSaving\": {\"lowest\": 1000, \"highest\": 2000}").matches(page))
        XCTAssertFalse(try target("\(price), \"specialVoucherSaving\": {\"lowest\": 5000}").matches(page))
    }

    func testAPageWithNoSpecialVoucherIsNotAMatchForAnItemThatAsksForOne() throws {
        let page = ProductPage(among: try labels(in: drawnCapture(saying: "P900 After Voucher")))

        XCTAssertTrue(try target(#""afterVoucherPrice": {"highest": 900}"#).matches(page))
        XCTAssertFalse(
            try target(#""afterVoucherPrice": {"highest": 900}, "specialVoucherSaving": {"lowest": 1}"#).matches(page))
    }

    func testAPageWithNoAfterVoucherPriceIsNeverAMatch() throws {
        let page = ProductPage(among: try labels(in: drawnCapture(saying: "P900")))

        XCTAssertFalse(try target(#""afterVoucherPrice": {"highest": 100000}"#).matches(page))
    }

    func testFindsWhereATargetItemIsNamedOnAScreenWhateverItsCase() async throws {
        let phone = RecordedPhone(captures: [try savedCapture("product-page-special-voucher")])
        let seen = try labels(in: try await phone.capture())

        let name = try XCTUnwrap(try target(#""afterVoucherPrice": {"highest": 1}"#, item: "iphone 17 pro max").name(among: seen))

        XCTAssertEqual(name.text, "Apple iPhone 17 Pro Max")
        XCTAssertNil(try target(#""afterVoucherPrice": {"highest": 1}"#, item: "MacBook Air").name(among: seen))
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
