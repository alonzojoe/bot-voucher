import BotVoucher
import XCTest

/// The real product page says 81,821 pesos after voucher, with a special voucher saving 1,669 for 1 more hour.
final class RunTests: XCTestCase {
    override func tearDown() { assertNoTapLandedByTheBottomBar() }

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

    func testChecksAnItemThatIsNoMatchOnceAMinuteAndSaysWhatThePageShows() async throws {
        let phone = try shopee()
        let rung = Rung()
        let waits = Waits()
        var said: [String] = []

        _ = try await BotVoucher.run(
            try config(#"{"item": "iPhone 17 Pro Max", "afterVoucherPrice": {"highest": 78000}}"#, minutes: 5),
            on: phone, time: waits.time, alarm: rung.alarm, say: { said.append($0) })

        XCTAssertEqual(rung.matches, [])
        XCTAssertEqual(waits.all.filter { $0 == 60 }.count, 5)
        XCTAssertEqual(
            said, Array(repeating: "iPhone 17 Pro Max is no match: ₱81,821 after voucher, special voucher saving ₱1,669.", count: 5))
        XCTAssertTrue(phone.taps.allSatisfy { $0.y < lowestTap })
    }

    func testAnItemThatIsNotFoundIsSkippedWithAWordAndTheOthersAreStillChecked() async throws {
        let rung = Rung()
        var said: [String] = []

        _ = try await BotVoucher.run(
            try config(
                #"""
                {"item": "MacBook Air", "afterVoucherPrice": {"highest": 60000}},
                {"item": "iPhone 17 Pro Max", "afterVoucherPrice": {"highest": 82000}}
                """#, minutes: 3),
            on: try shopee(), time: Waits().time, alarm: rung.alarm, say: { said.append($0) })

        XCTAssertEqual(
            said.first, "MacBook Air was not found within 10 screens of the top of the cart. Move it up, for example by adding it again.")
        XCTAssertEqual(rung.matches, [match])
    }

    func testStopsWhenNoTargetItemWasFoundInAWholeRound() async throws {
        let stop = try await BotVoucher.run(
            try config(#"{"item": "MacBook Air", "afterVoucherPrice": {"highest": 60000}}"#, minutes: 120),
            on: try shopee(), time: Waits().time, alarm: Rung().alarm, say: { _ in })

        XCTAssertEqual(stop, .noTargetItemFound)
    }

    func testStopsAfterThreeScreensInARowItCannotReadWithoutTappingAnyOfThem() async throws {
        let phone = try shopee()
        // No real capture of a verification screen exists, so one is drawn.
        phone.inTheWay = drawnCapture(saying: "Enter the code we sent you")
        let waits = Waits()

        let stop = try await BotVoucher.run(
            try config(#"{"item": "iPhone 17 Pro Max", "afterVoucherPrice": {"highest": 82000}}"#, minutes: 120),
            on: phone, time: waits.time, alarm: Rung().alarm, say: { _ in })

        XCTAssertEqual(stop, .notReadable(expected: "the cart"))
        XCTAssertEqual(waits.all.filter { $0 == 60 }.count, 2)
        XCTAssertEqual(phone.taps, [])
    }

    func testRefusesToStartOnACaptureTooNarrowToReadPrices() async throws {
        // The real cart capture is 318 pixels wide, the size at which a saving was misread.
        let phone = PretendShopee(cart: [try savedCapture("cart-items-covered")], page: try savedCapture("product-page-special-voucher"))

        do {
            _ = try await BotVoucher.run(
                try config(#"{"item": "iPhone 17 Pro Max", "afterVoucherPrice": {"highest": 82000}}"#, minutes: 10),
                on: phone, time: Waits().time, alarm: Rung().alarm, say: { _ in })
            XCTFail("the run should have refused to start")
        } catch {
            XCTAssertEqual(error as? RunError, .captureTooNarrow(318))
        }
        XCTAssertEqual(phone.taps, [])
        XCTAssertEqual(phone.scrolls, [])
    }

    func testGetsThePhoneBackBeforeJudgingTheSizeOfTheCapture() async throws {
        let phone = try shopee()
        // This connection screen was captured 318 pixels wide. It is the phone's screen that has to be wide enough.
        phone.inTheWay = try savedCapture("mirroring-timed-out")
        let rung = Rung()

        _ = try await BotVoucher.run(
            try config(#"{"item": "iPhone 17 Pro Max", "afterVoucherPrice": {"highest": 82000}}"#, minutes: 10),
            on: phone, time: Waits().time, alarm: rung.alarm, say: { _ in })

        XCTAssertEqual(rung.matches, [match])
    }

    func testTwoReadsThatDifferRingNoAlarmAndThePageIsClosed() async throws {
        // The fourth look at the page, which is the second read of its amounts, shows another price.
        let changed = drawnCapture(lines: [("P61,821 After Voucher", 0.6), ("Apple iPhone 17 Pro Max", 0.7), ("Add to Cart", 0.94)])
        let page = try savedCapture("product-page-special-voucher")
        let phone = PretendShopee(cart: [cartNaming("Apple iPhone 17 Pro Max")], pages: [page, page, page, changed])
        let rung = Rung()
        var said: [String] = []

        _ = try await BotVoucher.run(
            try config(#"{"item": "iPhone 17 Pro Max", "afterVoucherPrice": {"highest": 82000}}"#, minutes: 1),
            on: phone, time: Waits().time, alarm: rung.alarm, say: { said.append($0) })

        XCTAssertEqual(rung.matches, [])
        XCTAssertEqual(
            said,
            ["The phone did not show the same amounts twice on the product page of iPhone 17 Pro Max, so iPhone 17 Pro Max is left for the next pass."])
        XCTAssertEqual(phone.taps.count, 2)
    }

    func testASavingOutsideItsRangeRingsNoAlarmInARun() async throws {
        let rung = Rung()
        var said: [String] = []

        _ = try await BotVoucher.run(
            try config(
                #"{"item": "iPhone 17 Pro Max", "afterVoucherPrice": {"highest": 82000}, "specialVoucherSaving": {"lowest": 5000}}"#,
                minutes: 1),
            on: try shopee(), time: Waits().time, alarm: rung.alarm, say: { said.append($0) })

        XCTAssertEqual(rung.matches, [])
        XCTAssertEqual(said, ["iPhone 17 Pro Max is no match: ₱81,821 after voucher, special voucher saving ₱1,669."])
    }

    func testAPageWithNoAfterVoucherPriceRingsNoAlarmInARun() async throws {
        let plain = drawnCapture(lines: [("P83,490", 0.6), ("Apple iPhone 17 Pro Max", 0.7), ("Add to Cart", 0.94)])
        let rung = Rung()
        var said: [String] = []

        _ = try await BotVoucher.run(
            try config(#"{"item": "iPhone 17 Pro Max", "afterVoucherPrice": {"highest": 90000}}"#, minutes: 1),
            on: PretendShopee(cart: [cartNaming("Apple iPhone 17 Pro Max")], page: plain), time: Waits().time,
            alarm: rung.alarm, say: { said.append($0) })

        XCTAssertEqual(rung.matches, [])
        XCTAssertEqual(said, ["iPhone 17 Pro Max is no match: no after-voucher price."])
    }

    func testGetsThePhoneBackWhenAConnectionScreenShowsInTheMiddleOfARun() async throws {
        let phone = try shopee()
        phone.drops = (atLook: 12, to: try savedCapture("mirroring-iphone-in-use"))
        var said: [String] = []

        let stop = try await BotVoucher.run(
            try config(#"{"item": "iPhone 17 Pro Max", "afterVoucherPrice": {"highest": 78000}}"#, minutes: 6),
            on: phone, time: Waits().time, alarm: Rung().alarm, say: { said.append($0) })

        // The Connect button of the real screen was tapped, and the run carried on to its time limit.
        XCTAssertTrue(phone.taps.contains { abs($0.x - 0.5) < 0.03 && abs($0.y - 0.63) < 0.03 })
        XCTAssertEqual(said.last, "iPhone 17 Pro Max is no match: ₱81,821 after voucher, special voucher saving ₱1,669.")
        XCTAssertEqual(stop, .timeIsUp)
    }

    func testEndsWithTheReasonWhenThePhoneCannotBeGotBack() async throws {
        let phone = try shopee()
        phone.inTheWay = try savedCapture("mirroring-iphone-in-use")
        phone.inTheWayStays = true

        do {
            _ = try await BotVoucher.run(
                try config(#"{"item": "iPhone 17 Pro Max", "afterVoucherPrice": {"highest": 82000}}"#, minutes: 10),
                on: phone, time: Waits().time, alarm: Rung().alarm, say: { _ in })
            XCTFail("the run should have ended on the connection screen")
        } catch {
            XCTAssertEqual(error as? ConnectError, .notAvailable(.phoneInUse))
        }
    }

}

extension RunTests {
    func testSaysHowThePhoneWasGotBackAtTheStartAndInTheMiddleOfARun() async throws {
        let phone = PretendShopee(cart: [cartNaming("Apple iPhone 17 Pro Max")], page: try savedCapture("product-page-special-voucher"))
        phone.inTheWay = try savedCapture("mirroring-iphone-in-use")
        phone.drops = (atLook: 12, to: try savedCapture("mirroring-iphone-in-use"))
        var said: [String] = []

        _ = try await BotVoucher.run(
            try Config(json: #"{"watchList": [{"item": "iPhone 17 Pro Max", "afterVoucherPrice": {"highest": 78000}}], "timeLimitMinutes": 6}"#),
            on: phone, time: Waits().time, alarm: Rung().alarm, say: { said.append($0) })

        // Once for the screen in the way at the start, and once for the one that dropped in later.
        XCTAssertEqual(said.filter { $0 == "iPhone Mirroring shows iPhone in Use. Tapped Connect, try 1 of 3." }.count, 2)
        XCTAssertEqual(said.filter { $0 == "The connection screen is gone." }.count, 2)
    }
}

extension RunTests {
    func testAMatchIsSaidBeforeTheAlarmRingsSoThatItsLineCarriesTheTimeItWasFound() async throws {
        var said: [String] = []
        var saidWhenItRang: [String] = []

        _ = try await BotVoucher.run(
            try Config(json: #"{"watchList": [{"item": "iPhone 17 Pro Max", "afterVoucherPrice": {"highest": 82000}}], "timeLimitMinutes": 1}"#),
            on: PretendShopee(cart: [cartNaming("Apple iPhone 17 Pro Max")], page: try savedCapture("product-page-special-voucher")),
            time: Waits().time, alarm: { _ in saidWhenItRang = said }, say: { said.append($0) })

        XCTAssertEqual(saidWhenItRang, ["Match. iPhone 17 Pro Max is ₱81,821 after voucher, saving ₱1,669, ends in 1 Hour."])
        XCTAssertEqual(said.last, "The alarm was answered. iPhone 17 Pro Max is left alone for 60 minutes now.")
    }
}

extension RunTests {
    func testAPhoneThatIsNotThereIsFoundBeforeTheWaitForTheStartTimeAndNotAfterIt() async throws {
        let waits = Waits()
        var said: [String] = []

        do {
            _ = try await BotVoucher.run(
                try Config(json: #"{"watchList": [{"item": "iPhone 17 Pro Max", "afterVoucherPrice": {"highest": 78000}}], "startTime": "00:30"}"#),
                on: ClosedPhone(), time: waits.time, alarm: Rung().alarm, say: { said.append($0) })
            XCTFail("The run started without a phone")
        } catch {
            XCTAssertEqual(error as? PhoneError, .mirroringNotOpen)
        }

        // Found after the wait, the user would learn at the start time that nothing was watching.
        XCTAssertEqual(waits.all, [])
        XCTAssertEqual(said, [])
    }

    func testAStartTimeThatComesWhileThePhoneIsGotBackDoesNotBecomeTomorrow() async throws {
        let phone = PretendShopee(cart: [cartNaming("Apple iPhone 17 Pro Max")], page: try savedCapture("product-page-special-voucher"))
        phone.inTheWay = try savedCapture("mirroring-iphone-in-use")
        let waits = Waits()
        var said: [String] = []

        // The test clock starts at midnight. Getting the phone back takes 8 seconds, which is past the start time.
        _ = try await BotVoucher.run(
            try Config(
                json: #"""
                    {"watchList": [{"item": "iPhone 17 Pro Max", "afterVoucherPrice": {"highest": 78000}}],
                     "startTime": "00:00:05", "timeLimitMinutes": 1}
                    """#),
            on: phone, time: waits.time, alarm: Rung().alarm, say: { said.append($0) })

        XCTAssertFalse(said.contains { $0.hasPrefix("Waiting until") }, "\(said)")
        XCTAssertEqual(said.filter { $0.contains("is no match") }.count, 1)
    }

    func testSaysAStartTimeThatIsFarOffInHoursAndMinutes() async throws {
        var said: [String] = []

        _ = try await BotVoucher.run(
            try Config(
                json: #"""
                    {"watchList": [{"item": "iPhone 17 Pro Max", "afterVoucherPrice": {"highest": 78000}}],
                     "startTime": "01:01", "timeLimitMinutes": 1}
                    """#),
            on: PretendShopee(cart: [cartNaming("Apple iPhone 17 Pro Max")], page: try savedCapture("product-page-special-voucher")),
            time: Waits().time, alarm: Rung().alarm, say: { said.append($0) })

        XCTAssertEqual(said.first, "Waiting until 01:01:00 to start watching, which is in 1 hour and 1 minute.")
    }

    func testWaitsForItsStartTimeBeforeItStartsWatchingAndCountsItsTimeLimitFromThere() async throws {
        let phone = PretendShopee(cart: [cartNaming("Apple iPhone 17 Pro Max")], page: try savedCapture("product-page-special-voucher"))
        let waits = Waits()
        var said: [String] = []

        let stop = try await BotVoucher.run(
            try Config(
                json: #"""
                    {"watchList": [{"item": "iPhone 17 Pro Max", "afterVoucherPrice": {"highest": 78000}}],
                     "startTime": "00:30", "timeLimitMinutes": 2}
                    """#),
            on: phone, time: waits.time, alarm: Rung().alarm,
            say: { said.append($0) })

        // The test clock starts at midnight, so half past is 30 minutes away.
        XCTAssertEqual(said.first, "Waiting until 00:30:00 to start watching, which is in 30 minutes.")
        // A minute at a time, so that the clock is read again all through the wait.
        XCTAssertEqual(Array(waits.all.prefix(31)).filter { $0 == 60 }.count, 30)
        XCTAssertEqual(said[1], "The start time has come.")
        // Two passes fit in the two minutes after the start time. Counted from midnight, none would.
        XCTAssertEqual(said.filter { $0.contains("is no match") }.count, 2)
        XCTAssertEqual(stop, .timeIsUp)
    }
}

/// Shopee with the target item named on the first screen of the cart, and the real product page behind it.
private func shopee() throws -> PretendShopee {
    PretendShopee(cart: [cartNaming("Apple iPhone 17 Pro Max")], page: try savedCapture("product-page-special-voucher"))
}

private func config(_ watchList: String, minutes: Int) throws -> Config {
    try Config(json: "{\"watchList\": [\(watchList)], \"timeLimitMinutes\": \(minutes)}")
}
