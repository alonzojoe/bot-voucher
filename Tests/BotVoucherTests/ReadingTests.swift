@testable import BotVoucher
import XCTest

final class ReadingTests: XCTestCase {
    func testReadsTheTextOnThePhoneAndWhereItIs() async throws {
        let phone = RecordedPhone(captures: [try savedCapture("mirroring-timed-out")])

        let seen = try labels(in: try await phone.capture())

        XCTAssertTrue(seen.contains { $0.text == "Timed Out" })
        let connect = try XCTUnwrap(seen.first { $0.text == "Connect" })
        XCTAssertEqual(connect.center.x, 0.5, accuracy: 0.05)
        XCTAssertEqual(connect.center.y, 0.68, accuracy: 0.05)
    }

    func testACaptureThatHasNotChangedSinceTheLastLookIsNotReadAgain() throws {
        // Another capture first, so that the one counted here is not already the last one read.
        _ = try labels(in: try savedCapture("mirroring-timed-out"))
        let before = capturesRead

        let first = try labels(in: try savedCapture("product-page-special-voucher"))
        let again = try labels(in: try savedCapture("product-page-special-voucher"))

        XCTAssertEqual(again, first)
        XCTAssertEqual(capturesRead - before, 1)
    }

    func testTheRecordedPhoneRemembersEveryScroll() async throws {
        let phone = RecordedPhone(captures: [try savedCapture("mirroring-timed-out")])

        try await phone.scroll(by: 0.5)
        try await phone.scroll(by: -10)

        XCTAssertEqual(phone.scrolls, [0.5, -10])
    }
}

func savedCapture(_ name: String) throws -> CGImage {
    let file = try XCTUnwrap(Bundle.module.url(forResource: name, withExtension: "png", subdirectory: "Captures"))
    return try loadCapture(from: file)
}
