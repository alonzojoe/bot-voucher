import BotVoucher
import XCTest

final class ProductPageTests: XCTestCase {
    func testReadsTheAfterVoucherPriceOnARealProductPage() async throws {
        let phone = RecordedPhone(captures: [try savedCapture("product-page-special-voucher")])

        let page = ProductPage(among: try labels(in: try await phone.capture()))

        XCTAssertEqual(page.afterVoucherPrice, 81_821)
    }
}
