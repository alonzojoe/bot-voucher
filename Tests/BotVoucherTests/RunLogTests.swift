import BotVoucher
import XCTest

final class RunLogTests: XCTestCase {
    private let file = FileManager.default.temporaryDirectory.appendingPathComponent("\(UUID().uuidString).log")
    private let utc = TimeZone(identifier: "UTC")!

    override func tearDown() { try? FileManager.default.removeItem(at: file) }

    func testAddsALineWithTheDateAndTimeAndWhatHappened() throws {
        try log("iPhone 17 Pro Max is no match.", to: file, at: Date(timeIntervalSince1970: 1_798_848_000), in: utc)

        XCTAssertEqual(try String(contentsOf: file, encoding: .utf8), "2027-01-02 00:00:00  iPhone 17 Pro Max is no match.\n")
    }
}
