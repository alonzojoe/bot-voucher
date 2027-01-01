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

    func testARunLogThatAlreadyHasLinesKeepsThem() throws {
        try log("The run started.", to: file, at: Date(timeIntervalSince1970: 1_798_848_000), in: utc)
        try log("The run stopped. The time limit was reached.", to: file, at: Date(timeIntervalSince1970: 1_798_855_200), in: utc)

        XCTAssertEqual(
            try String(contentsOf: file, encoding: .utf8),
            """
            2027-01-02 00:00:00  The run started.
            2027-01-02 02:00:00  The run stopped. The time limit was reached.

            """)
    }

    func testSaysWhichFileCouldNotBeWrittenWhenItsFolderIsNotThere() {
        let nowhere = URL(fileURLWithPath: "/nowhere/at/all/bot-voucher.log")

        XCTAssertThrowsError(try log("The run started.", to: nowhere, at: Date())) {
            XCTAssertEqual($0 as? RunLogError, .cannotBeWritten("/nowhere/at/all/bot-voucher.log"))
        }
    }

    func testStartsANewLineWhenTheFileDoesNotEndInOne() throws {
        try Data("a line someone cut short".utf8).write(to: file)

        try log("The run started.", to: file, at: Date(timeIntervalSince1970: 1_798_848_000), in: utc)

        XCTAssertEqual(
            try String(contentsOf: file, encoding: .utf8),
            "a line someone cut short\n2027-01-02 00:00:00  The run started.\n")
    }
}
