import BotVoucher
import XCTest

/// The real product page says 81,821 pesos after voucher, with a special voucher saving 1,669 for 1 more hour.
final class RunTests: XCTestCase {
    private let match = Match(item: "iPhone 17 Pro Max", afterVoucherPrice: 81_821, specialVoucherSaving: 1_669, timeLeft: "1 Hour")

    func testAMatchRingsTheAlarmAndTheRunGoesOnUntilItsTimeIsUp() async throws {
        let phone = try shopee()
        let rung = Rung()

        let stop = try await BotVoucher.run(
            try config(#"{"item": "iPhone 17 Pro Max", "afterVoucherPrice": {"highest": 82000}}"#, minutes: 10),
            on: phone, time: Waits().time, alarm: rung.alarm, say: { _ in })

        XCTAssertEqual(rung.matches.first, match)
        XCTAssertEqual(stop, .timeIsUp)
        XCTAssertTrue(phone.taps.allSatisfy { $0.y < lowestTap })
    }
    func testAMatchedItemIsLeftAloneForSixtyMinutesAndCheckedAgainAfter() async throws {
        let phone = try shopee()
        let rung = Rung()

        _ = try await BotVoucher.run(
            try config(#"{"item": "iPhone 17 Pro Max", "afterVoucherPrice": {"highest": 82000}}"#, minutes: 130),
            on: phone, time: Waits().time, alarm: rung.alarm, say: { _ in })

        // At the start, after one hour and after two. A special voucher lasts 59 minutes, so none rings twice.
        XCTAssertEqual(rung.matches, [match, match, match])
    }

// more tests
}

/// Shopee with the target item named on the first screen of the cart, and the real product page behind it.
private func shopee() throws -> PretendShopee {
    PretendShopee(cart: [cartNaming("Apple iPhone 17 Pro Max")], page: try savedCapture("product-page-special-voucher"))
}

private func config(_ watchList: String, minutes: Int) throws -> Config {
    try Config(json: "{\"watchList\": [\(watchList)], \"timeLimitMinutes\": \(minutes)}")
}
