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

    func testAnythingElsePassesTheCheck() async throws {
        let phone = RecordedPhone(captures: [drawnCapture(saying: "Shopping Cart")])

        let found = await checks(on: phone)

        let check = try XCTUnwrap(found.first { $0.name == "No connection screen is showing" })
        XCTAssertTrue(check.passed)
        XCTAssertNil(check.advice)
    }
}
