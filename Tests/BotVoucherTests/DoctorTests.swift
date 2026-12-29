import BotVoucher
import XCTest

final class DoctorTests: XCTestCase {
    func testAConnectionScreenFailsTheCheckAndTheAdviceNamesIt() async throws {
        let phone = RecordedPhone(captures: [try savedCapture("mirroring-timed-out")])

        let found = await checks(on: phone)

        let check = try XCTUnwrap(found.first { $0.name == "No connection screen is showing" })
        XCTAssertFalse(check.passed)
        XCTAssertTrue(try XCTUnwrap(check.advice).contains("Timed Out"))
    }

    func testACaptureThatFailsIsAFailedCheckWithTheReason() async throws {
        let found = await checks(on: ClosedPhone())

        XCTAssertEqual(found.map(\.passed), [false])
        XCTAssertEqual(found.first?.advice, PhoneError.mirroringNotOpen.errorDescription)
    }

    func testShowsTheSizeOfTheCapture() async throws {
        let phone = RecordedPhone(captures: [try savedCapture("mirroring-timed-out")])

        let found = await checks(on: phone)

        XCTAssertTrue(found.contains { $0.name == "The capture is 318 by 701 pixels" && $0.passed }, "\(found)")
    }

    func testAnythingElsePassesTheCheck() async throws {
        let phone = RecordedPhone(captures: [drawnCapture(saying: "Shopping Cart")])

        let found = await checks(on: phone)

        let check = try XCTUnwrap(found.first { $0.name == "No connection screen is showing" })
        XCTAssertTrue(check.passed)
        XCTAssertNil(check.advice)
    }
}

/// A phone with iPhone Mirroring closed: nothing to capture and nothing to tap.
struct ClosedPhone: Phone {
    func capture() async throws -> CGImage { throw PhoneError.mirroringNotOpen }
    func tap(_ point: CGPoint) async throws { throw PhoneError.mirroringNotOpen }
}
