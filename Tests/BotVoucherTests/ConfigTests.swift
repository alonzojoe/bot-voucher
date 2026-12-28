import BotVoucher
import XCTest

final class ConfigTests: XCTestCase {
    func testReadsTheTargetsAndThePace() throws {
        let config = try Config(
            json: """
                {"targetItem": "Wireless Earbuds", "targetVoucher": "₱100 off",
                 "secondsBetweenPasses": 45, "timeLimitMinutes": 60}
                """)

        XCTAssertEqual(config.targetItem, "Wireless Earbuds")
        XCTAssertEqual(config.targetVoucher, "₱100 off")
        XCTAssertEqual(config.secondsBetweenPasses, 45)
        XCTAssertEqual(config.timeLimitMinutes, 60)
    }

    func testPassesEveryThirtySecondsForTwoHoursUnlessToldOtherwise() throws {
        let config = try Config(json: #"{"targetItem": "Wireless Earbuds", "targetVoucher": "₱100 off"}"#)

        XCTAssertEqual(config.secondsBetweenPasses, 30)
        XCTAssertEqual(config.timeLimitMinutes, 120)
    }

    func testRefusesAConfigWithNoTargetItemOrTargetVoucher() {
        let incomplete = [
            #"{"targetVoucher": "₱100 off"}"#: ConfigError.missing("target item"),
            #"{"targetItem": "   ", "targetVoucher": "₱100 off"}"#: .missing("target item"),
            #"{"targetItem": "Wireless Earbuds"}"#: .missing("target voucher"),
            #"{"targetItem": "Wireless Earbuds", "targetVoucher": ""}"#: .missing("target voucher"),
        ]

        for (json, reason) in incomplete {
            XCTAssertThrowsError(try Config(json: json), json) { XCTAssertEqual($0 as? ConfigError, reason) }
        }
    }
}
