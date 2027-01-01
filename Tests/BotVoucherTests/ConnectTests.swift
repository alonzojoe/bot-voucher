import AppKit
import BotVoucher
import XCTest

final class ConnectTests: XCTestCase {
    func testTapsConnectWhenMirroringHasTimedOut() async throws {
        let phone = RecordedPhone(captures: [
            try savedCapture("mirroring-timed-out"), drawnCapture(saying: "Shopping Cart"),
        ])
        let waits = Waits()

        try await connect(phone, time: waits.time)

        XCTAssertEqual(phone.taps.count, 1)
        XCTAssertEqual(try XCTUnwrap(phone.taps.first).x, 0.5, accuracy: 0.05)
        XCTAssertEqual(try XCTUnwrap(phone.taps.first).y, 0.68, accuracy: 0.05)
        XCTAssertEqual(waits.all.count, 1)
    }

    func testTapsTryAgainWhenTheIPhoneWasNotFound() async throws {
        let phone = RecordedPhone(captures: [
            try savedCapture("mirroring-iphone-not-found"), drawnCapture(saying: "Shopping Cart"),
        ])

        try await connect(phone, time: Waits().time)

        XCTAssertEqual(phone.taps.count, 1)
        XCTAssertEqual(try XCTUnwrap(phone.taps.first).x, 0.5, accuracy: 0.05)
        XCTAssertEqual(try XCTUnwrap(phone.taps.first).y, 0.67, accuracy: 0.05)
    }

    func testTapsConnectWhenTheIPhoneHasToBeUnlockedFirst() async throws {
        let phone = RecordedPhone(captures: [
            try savedCapture("mirroring-unlock-your-iphone"), drawnCapture(saying: "Shopping Cart"),
        ])

        try await connect(phone, time: Waits().time)

        XCTAssertEqual(phone.taps.count, 1)
        XCTAssertEqual(try XCTUnwrap(phone.taps.first).x, 0.5, accuracy: 0.05)
        XCTAssertEqual(try XCTUnwrap(phone.taps.first).y, 0.67, accuracy: 0.05)
    }

    func testTapsConnectWhenMirroringEndedBecauseTheIPhoneWasUsed() async throws {
        let phone = RecordedPhone(captures: [
            try savedCapture("mirroring-iphone-in-use"), drawnCapture(saying: "Shopping Cart"),
        ])

        try await connect(phone, time: Waits().time)

        XCTAssertEqual(phone.taps.count, 1)
        XCTAssertEqual(try XCTUnwrap(phone.taps.first).x, 0.5, accuracy: 0.05)
        XCTAssertEqual(try XCTUnwrap(phone.taps.first).y, 0.63, accuracy: 0.05)
    }

    func testSaysEachTryAndHowItEnded() async throws {
        let phone = RecordedPhone(captures: [
            try savedCapture("mirroring-timed-out"), try savedCapture("mirroring-iphone-camera-in-use"),
            drawnCapture(saying: "Shopping Cart"),
        ])
        var said: [String] = []

        try await connect(phone, time: Waits().time, say: { said.append($0) })

        XCTAssertEqual(
            said,
            [
                "iPhone Mirroring shows Timed Out. Tapped Connect, try 1 of 3.",
                "iPhone Mirroring shows iPhone Camera in Use. Waiting for it, try 2 of 3.",
                "The connection screen is gone.",
            ])
    }

    func testSaysThatItGaveUpAndOnWhichScreen() async throws {
        var said: [String] = []

        try? await connect(
            RecordedPhone(captures: [try savedCapture("mirroring-timed-out")]), time: Waits().time, say: { said.append($0) })

        XCTAssertEqual(said.count, 4)
        XCTAssertEqual(said.last, "iPhone Mirroring still shows Timed Out after 3 tries.")
    }

    func testSaysNothingWhenNoConnectionScreenIsShowing() async throws {
        var said: [String] = []

        try await connect(RecordedPhone(captures: [drawnCapture(saying: "Shopping Cart")]), time: Waits().time, say: { said.append($0) })

        XCTAssertEqual(said, [])
    }

    func testGivesUpAfterThreeTriesOnAScreenThatNeverChanges() async throws {
        let phone = RecordedPhone(captures: [try savedCapture("mirroring-timed-out")])
        let waits = Waits()

        do {
            try await connect(phone, time: waits.time)
            XCTFail("connect should have given up")
        } catch {
            XCTAssertEqual(error as? ConnectError, .notAvailable(.timedOut))
        }
        XCTAssertEqual(phone.taps.count, 3)
        XCTAssertEqual(waits.all.count, 3)
    }

    func testWaitsAndLooksAgainWhileTheWindowIsStillEmpty() async throws {
        let phone = RecordedPhone(captures: [drawnCapture(saying: ""), drawnCapture(saying: "Shopping Cart")])
        let waits = Waits()

        try await connect(phone, time: waits.time)

        XCTAssertEqual(phone.taps, [])
        XCTAssertEqual(waits.all.count, 1)
    }

    func testWaitsWithoutTappingWhileTheIPhoneCameraIsInUse() async throws {
        let phone = RecordedPhone(captures: [
            try savedCapture("mirroring-iphone-camera-in-use"), drawnCapture(saying: "Shopping Cart"),
        ])
        let waits = Waits()

        try await connect(phone, time: waits.time)

        XCTAssertEqual(phone.taps, [])
        XCTAssertEqual(waits.all.count, 1)
    }

    func testLeavesAPhoneThatIsAlreadyShowingAlone() async throws {
        let phone = RecordedPhone(captures: [drawnCapture(saying: "Shopping Cart")])
        let waits = Waits()

        try await connect(phone, time: waits.time)

        XCTAssertEqual(phone.taps, [])
        XCTAssertEqual(waits.all, [])
    }
}

/// Remembers every wait the bot asked for, and makes none of them. Its clock moves on by what was waited.
final class Waits {
    private(set) var all: [TimeInterval] = []
    let start = Date(timeIntervalSince1970: 0)
    var time: Time {
        // The clock starts at midnight, on a calendar that does not depend on where the tests run.
        Time(now: { self.start.addingTimeInterval(self.all.reduce(0, +)) }, wait: { self.all.append($0) }, calendar: utcCalendar)
    }
}

/// A stand-in for a capture that does not exist yet: plain text on white, the size of the mirroring window
/// after View, Larger.
func drawnCapture(saying text: String) -> CGImage {
    drawnCapture(lines: [(text, 0.5)])
}

/// The same with several lines, each at a fraction of the height from the top.
func drawnCapture(lines: [(text: String, fromTop: Double)]) -> CGImage {
    let size = CGSize(width: 410, height: 898)
    let image = NSImage(size: size, flipped: false) { area in
        NSColor.white.setFill()
        area.fill()
        for line in lines {
            (line.text as NSString).draw(
                at: CGPoint(x: 60, y: size.height * (1 - line.fromTop) - 12),
                withAttributes: [.font: NSFont.systemFont(ofSize: 20), .foregroundColor: NSColor.black])
        }
        return true
    }
    return image.cgImage(forProposedRect: nil, context: nil, hints: nil)!
}
