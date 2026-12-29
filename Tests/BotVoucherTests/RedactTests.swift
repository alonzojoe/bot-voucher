import BotVoucher
import XCTest

final class RedactTests: XCTestCase {
    func testCoveredWordsCanNoLongerBeReadAndTheRestStillCan() throws {
        let capture = try savedCapture("mirroring-timed-out")

        let covered = try redact(capture, words: ["timed out"])

        let texts = try labels(in: covered).map { $0.text.lowercased() }
        XCTAssertFalse(texts.contains { $0.contains("timed out") }, "\(texts)")
        XCTAssertTrue(texts.contains("connect"), "\(texts)")
    }

    func testFailsWhenNamedWordsAreNotOnTheCapture() throws {
        let capture = try savedCapture("mirroring-timed-out")

        XCTAssertThrowsError(try redact(capture, words: ["timed out", "Wireless Earbuds"])) {
            XCTAssertEqual($0 as? RedactError, .wordsNotFound("Wireless Earbuds"))
        }
    }
}
