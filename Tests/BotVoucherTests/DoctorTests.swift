import BotVoucher
import XCTest

final class DoctorTests: XCTestCase {
    func testAConnectionScreenFailsTheCheckAndTheAdviceNamesIt() async throws {
        let phone = RecordedPhone(captures: [try savedCapture("mirroring-timed-out")])

        let found = await findings(on: phone)
        let check = try XCTUnwrap(found.first { $0.name == "No connection screen is showing" })

        XCTAssertFalse(check.passed)
        XCTAssertTrue(try XCTUnwrap(check.advice).contains("Timed Out"))
    }

    func testACaptureThatFailsIsNotTakenForAConnectionScreen() async throws {
        let found = await findings(on: ClosedPhone())

        XCTAssertEqual(found.map(\.name), ["The phone could be looked at"])
        XCTAssertFalse(found[0].passed)
        XCTAssertTrue(try XCTUnwrap(found[0].advice).contains(PhoneError.mirroringNotOpen.localizedDescription))
    }

    func testACaptureTooNarrowToReadPricesFailsItsCheckAndSaysHowToMakeItLarger() async throws {
        // This capture is 318 pixels wide, the size at which a saving was misread on the real phone.
        let phone = RecordedPhone(captures: [try savedCapture("mirroring-timed-out")])

        let found = await findings(on: phone)
        let check = try XCTUnwrap(found.first { $0.name == "The capture is wide enough to read" })

        XCTAssertFalse(check.passed)
        XCTAssertTrue(try XCTUnwrap(check.advice).contains("318"))
        XCTAssertTrue(try XCTUnwrap(check.advice).contains("Larger"))
    }

    func testACaptureAtTheLargerWindowSizeIsWideEnough() async throws {
        // This capture is 410 pixels wide, taken after View, Larger.
        let phone = RecordedPhone(captures: [try savedCapture("mirroring-iphone-in-use")])

        let found = await findings(on: phone)
        let check = try XCTUnwrap(found.first { $0.name == "The capture is wide enough to read" })

        XCTAssertTrue(check.passed)
    }

    func testAnythingElsePassesTheCheck() async throws {
        let phone = RecordedPhone(captures: [drawnCapture(saying: "Shopping Cart")])

        let found = await findings(on: phone)
        let check = try XCTUnwrap(found.first { $0.name == "No connection screen is showing" })

        XCTAssertTrue(check.passed)
        XCTAssertNil(check.advice)
    }
}

/// A phone with iPhone Mirroring closed: nothing to capture and nothing to tap.
struct ClosedPhone: Phone {
    func capture() async throws -> CGImage { throw PhoneError.mirroringNotOpen }
    func tap(_ point: CGPoint) async throws { throw PhoneError.mirroringNotOpen }
    func scroll(by screens: Double) async throws { throw PhoneError.mirroringNotOpen }
}
