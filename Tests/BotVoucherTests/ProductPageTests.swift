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

    func testReadsAPriceWhetherThePesoSignComesOutAsTheSignOrAsALetterP() throws {
        for sign in ["₱", "P"] {
            let seen = try labels(in: drawnCapture(saying: "\(sign)1,500 After Voucher"))

            XCTAssertEqual(ProductPage(among: seen).afterVoucherPrice, 1_500, seen.map(\.text).joined())
        }
    }

    func testAThousandsCommaThatComesOutAsADotDoesNotShrinkThePrice() throws {
        // Read as 81 pesos, this would be a match for any range with only a highest amount.
        let page = ProductPage(among: try labels(in: drawnCapture(saying: "P81.821 After Voucher")))

        XCTAssertEqual(page.afterVoucherPrice, 81_821)
    }
}
