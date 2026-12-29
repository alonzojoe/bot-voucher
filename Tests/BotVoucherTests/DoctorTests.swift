import BotVoucher
import XCTest

final class DoctorTests: XCTestCase {
    func testAConnectionScreenFailsTheCheckAndTheAdviceNamesIt() async throws {
        let phone = RecordedPhone(captures: [try savedCapture("mirroring-timed-out")])

        let check = await findings(on: phone).check

        XCTAssertEqual(check.name, "No connection screen is showing")
        XCTAssertFalse(check.passed)
        XCTAssertTrue(try XCTUnwrap(check.advice).contains("Timed Out"))
    }

    func testACaptureThatFailsIsNotTakenForAConnectionScreen() async throws {
        let found = await findings(on: ClosedPhone())

        XCTAssertEqual(found.check.name, "The phone could be looked at")
        XCTAssertFalse(found.check.passed)
        XCTAssertTrue(try XCTUnwrap(found.check.advice).contains(PhoneError.mirroringNotOpen.localizedDescription))
        XCTAssertNil(found.captureSize)
    }

    func testShowsTheSizeOfTheCaptureWithoutJudgingIt() async throws {
        let phone = RecordedPhone(captures: [try savedCapture("mirroring-timed-out")])

        let found = await findings(on: phone)

        XCTAssertEqual(found.captureSize, "318 by 701 pixels")
    }

    func testAnythingElsePassesTheCheck() async throws {
        let phone = RecordedPhone(captures: [drawnCapture(saying: "Shopping Cart")])

        let check = await findings(on: phone).check

        XCTAssertEqual(check.name, "No connection screen is showing")
        XCTAssertTrue(check.passed)
        XCTAssertNil(check.advice)
    }
}

/// A phone with iPhone Mirroring closed: nothing to capture and nothing to tap.
struct ClosedPhone: Phone {
    func capture() async throws -> CGImage { throw PhoneError.mirroringNotOpen }
    func tap(_ point: CGPoint) async throws { throw PhoneError.mirroringNotOpen }
}
