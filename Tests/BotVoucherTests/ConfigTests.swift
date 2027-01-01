import BotVoucher
import XCTest

final class ConfigTests: XCTestCase {
    func testReadsAWatchListOfTargetItemsWithTheirRanges() throws {
        let config = try Config(
            json: """
                {"watchList": [
                    {"item": "iPhone 17 Pro Max",
                     "afterVoucherPrice": {"lowest": 70000, "highest": 78000},
                     "specialVoucherSaving": {"lowest": 5000, "highest": 20000}},
                    {"item": "MacBook Air", "afterVoucherPrice": {"lowest": 60000, "highest": 80000}}
                 ],
                 "secondsBetweenPasses": 90, "timeLimitMinutes": 60}
                """)

        XCTAssertEqual(config.watchList.map(\.item), ["iPhone 17 Pro Max", "MacBook Air"])
        XCTAssertEqual(config.watchList[0].afterVoucherPrice, PesoRange(lowest: 70_000, highest: 78_000))
        XCTAssertEqual(config.watchList[0].specialVoucherSaving, PesoRange(lowest: 5_000, highest: 20_000))
        XCTAssertNil(config.watchList[1].specialVoucherSaving)
        XCTAssertEqual(config.secondsBetweenPasses, 90)
        XCTAssertEqual(config.timeLimitMinutes, 60)
    }

    func testChecksOneItemAMinuteForTwoHoursUnlessToldOtherwise() throws {
        let config = try Config(json: "{\(watchList)}")

        // A special voucher lasts 59 minutes, so a minute between passes is plenty.
        XCTAssertEqual(config.secondsBetweenPasses, 60)
        XCTAssertEqual(config.timeLimitMinutes, 120)
    }

    func testRefusesAConfigWithNoWatchListOrAnItemWithNoName() {
        let price = #""afterVoucherPrice": {"highest": 900}"#
        let incomplete = [
            "{}": ConfigError.missing("watch list"),
            #"{"watchList": []}"#: .missing("watch list"),
            "{\"watchList\": [{\(price)}]}": .missing("item in the watch list"),
            "{\"watchList\": [{\"item\": \"  \", \(price)}]}": .missing("item in the watch list"),
        ]

        for (json, reason) in incomplete {
            XCTAssertThrowsError(try Config(json: json), json) { XCTAssertEqual($0 as? ConfigError, reason) }
        }
    }

    func testRefusesATargetItemWithNoAfterVoucherPriceRange() {
        let json = #"{"watchList": [{"item": "Wireless Earbuds", "specialVoucherSaving": {"lowest": 100}}]}"#

        XCTAssertThrowsError(try Config(json: json)) {
            XCTAssertEqual($0 as? ConfigError, .missing("after-voucher price range for Wireless Earbuds"))
        }
    }

    func testARangeCanLeaveOutItsLowestOrItsHighestButNotBoth() throws {
        let open = try Config(
            json: #"""
                {"watchList": [{"item": "Wireless Earbuds", "afterVoucherPrice": {"highest": 900},
                                "specialVoucherSaving": {"lowest": 100}}]}
                """#)

        XCTAssertEqual(open.watchList[0].afterVoucherPrice, PesoRange(lowest: nil, highest: 900))
        XCTAssertEqual(open.watchList[0].specialVoucherSaving, PesoRange(lowest: 100, highest: nil))
        XCTAssertThrowsError(try Config(json: #"{"watchList": [{"item": "Wireless Earbuds", "afterVoucherPrice": {}}]}"#)) {
            XCTAssertEqual($0 as? ConfigError, .emptyRange)
        }
    }

    func testRefusesARangeWhoseLowestIsAboveItsHighest() {
        let json = #"{"watchList": [{"item": "Wireless Earbuds", "afterVoucherPrice": {"lowest": 900, "highest": 700}}]}"#

        XCTAssertThrowsError(try Config(json: json)) {
            XCTAssertEqual($0 as? ConfigError, .lowestAboveHighest(lowest: 900, highest: 700))
        }
    }

    func testRefusesAShopVoucherRangeWhileShopVouchersCannotBeRead() {
        let json = #"""
            {"watchList": [{"item": "Wireless Earbuds", "afterVoucherPrice": {"highest": 900},
                            "shopVoucherSaving": {"lowest": 50}}]}
            """#

        // Reading it silently as not set would have the user believe the bot is watching for it.
        XCTAssertThrowsError(try Config(json: json)) {
            XCTAssertEqual($0 as? ConfigError, .shopVoucherNotReadable)
        }
    }

    func testReadsTheConfigFromAFile() throws {
        let file = FileManager.default.temporaryDirectory.appendingPathComponent("\(UUID().uuidString).json")
        try "{\(watchList)}".write(to: file, atomically: true, encoding: .utf8)
        defer { try? FileManager.default.removeItem(at: file) }

        XCTAssertEqual(try Config(file: file).watchList.map(\.item), ["Wireless Earbuds"])
    }

    func testReadsTheAlarmSoundWhenTheConfigNamesOne() throws {
        let named = try Config(json: "{\(watchList), \"alarmSound\": \"/Users/me/Music/siren.mp3\"}")
        let unnamed = try Config(json: "{\(watchList)}")

        XCTAssertEqual(named.alarmSound, "/Users/me/Music/siren.mp3")
        XCTAssertNil(unnamed.alarmSound)
    }

    func testNamesTheRunLogAndUsesADefaultNameWhenItIsLeftOut() throws {
        let named = try Config(json: "{\(watchList), \"runLog\": \"/Users/me/voucher.log\"}")
        let unnamed = try Config(json: "{\(watchList)}")

        XCTAssertEqual(named.runLog, "/Users/me/voucher.log")
        XCTAssertEqual(unnamed.runLog, "bot-voucher.log")
    }

    func testReadsAStartTimeWithOrWithoutSeconds() throws {
        let short = try Config(json: "{\(watchList), \"startTime\": \"23:59\"}")
        let long = try Config(json: "{\(watchList), \"startTime\": \"00:05:30\"}")

        XCTAssertEqual(short.startTime, TimeOfDay(hour: 23, minute: 59, second: 0))
        XCTAssertEqual(long.startTime, TimeOfDay(hour: 0, minute: 5, second: 30))
    }

    func testAConfigWithoutAStartTimeStartsAtOnce() throws {
        XCTAssertNil(try Config(json: "{\(watchList)}").startTime)
    }

    func testRefusesAStartTimeThatIsNotATimeOfDay() {
        // The last five are slips of the hand. Read loosely, 07:5 would start a run 45 minutes before 07:50.
        for text in ["soon", "25:00", "12:60", "12", "12:30:99", "12:30:", "1:2:3:4", "-1:30", "07:5", "7:05", "+5:30", "007:05", " 07:05"] {
            XCTAssertThrowsError(try Config(json: "{\(watchList), \"startTime\": \"\(text)\"}"), text) {
                XCTAssertEqual($0 as? ConfigError, .notATimeOfDay(text))
            }
        }
    }

    func testRefusesAPaceOrTimeLimitOfZeroOrLess() {
        let impatient = [
            "{\(watchList), \"secondsBetweenPasses\": 0}": ConfigError.notAboveZero("seconds between passes"),
            "{\(watchList), \"secondsBetweenPasses\": -5}": .notAboveZero("seconds between passes"),
            "{\(watchList), \"timeLimitMinutes\": 0}": .notAboveZero("time limit"),
        ]

        for (json, reason) in impatient {
            XCTAssertThrowsError(try Config(json: json), json) { XCTAssertEqual($0 as? ConfigError, reason) }
        }
    }
}

/// A watch list that is fine, for tests about the rest of the config.
private let watchList = #""watchList": [{"item": "Wireless Earbuds", "afterVoucherPrice": {"highest": 900}}]"#
