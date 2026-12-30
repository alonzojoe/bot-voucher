import BotVoucher
import XCTest

/// The real product page says 81,821 pesos after voucher, with a special voucher saving 1,669 for 1 more hour.
final class VerdictTests: XCTestCase {
    func testAMatchSaysTheItemThePriceTheSavingAndTheTimeLeft() async throws {
        let phone = RecordedPhone(captures: [try savedCapture("product-page-special-voucher")])
        let item = try target(#""afterVoucherPrice": {"highest": 82000}"#)

        let verdict = try await verdict(for: item, on: phone, time: Waits().time)

        XCTAssertEqual(
            verdict,
            .match(Match(item: "iPhone 17 Pro Max", afterVoucherPrice: 81_821, specialVoucherSaving: 1_669, timeLeft: "1 Hour")))
    }

    func testAPageOutsideItsRangesIsNoMatchAndIsReadOnlyOnce() async throws {
        let phone = RecordedPhone(captures: [try savedCapture("product-page-special-voucher")])
        let item = try target(#""afterVoucherPrice": {"highest": 78000}"#)
        let waits = Waits()

        let verdict = try await verdict(for: item, on: phone, time: waits.time)

        XCTAssertEqual(verdict, .noMatch(afterVoucherPrice: 81_821, specialVoucherSaving: 1_669))
        XCTAssertEqual(waits.all, [])
    }
}
