import BotVoucher
import XCTest

final class ProductPageTests: XCTestCase {
    func testReadsTheAfterVoucherPriceOnARealProductPage() async throws {
        let phone = RecordedPhone(captures: [try savedCapture("product-page-special-voucher")])

        let page = ProductPage(among: try labels(in: try await phone.capture()))

        XCTAssertEqual(page.afterVoucherPrice, 81_821)
    }

    func testReadsTheSavingOfTheSpecialVoucherInPesos() async throws {
        let phone = RecordedPhone(captures: [try savedCapture("product-page-special-voucher")])

        let page = ProductPage(among: try labels(in: try await phone.capture()))

        // The page writes it short, as 1.669K.
        XCTAssertEqual(page.specialVoucherSaving, 1_669)
    }

    func testReadsHowLongTheSpecialVoucherHasLeft() async throws {
        let phone = RecordedPhone(captures: [try savedCapture("product-page-special-voucher")])

        let page = ProductPage(among: try labels(in: try await phone.capture()))

        XCTAssertEqual(page.timeLeft, "1 Hour")
    }

    func testAPageWhosePriceIsNotMarkedAfterVoucherHasNoAfterVoucherPrice() throws {
        let page = ProductPage(among: try labels(in: drawnCapture(saying: "P83,490")))

        XCTAssertNil(page.afterVoucherPrice)
        XCTAssertNil(page.specialVoucherSaving)
        XCTAssertNil(page.timeLeft)
    }
}
