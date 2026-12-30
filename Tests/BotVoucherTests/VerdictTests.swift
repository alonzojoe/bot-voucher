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

    func testAMatchIsOnlyBelievedWhenASecondReadAMomentLaterAgrees() async throws {
        let item = try target(#""afterVoucherPrice": {"highest": 82000}"#)
        let agreeing = RecordedPhone(captures: [
            try savedCapture("product-page-special-voucher"), try savedCapture("product-page-special-voucher"),
        ])
        let differing = RecordedPhone(captures: [
            try savedCapture("product-page-special-voucher"), drawnCapture(saying: "P61,821 After Voucher"),
        ])
        let waits = Waits()

        let believed = try await verdict(for: item, on: agreeing, time: waits.time)
        let doubted = try await verdict(for: item, on: differing, time: Waits().time)

        guard case .match = believed else { return XCTFail("two reads that agree are a match") }
        XCTAssertEqual(waits.all.count, 1)
        XCTAssertEqual(doubted, .readsDiffer)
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
