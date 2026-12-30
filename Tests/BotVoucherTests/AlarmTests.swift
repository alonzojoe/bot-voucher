import BotVoucher
import XCTest

final class AlarmTests: XCTestCase {
    func testAMatchIsSummedUpInOneLineForTheNotification() {
        let whole = Match(item: "iPhone 17 Pro Max", afterVoucherPrice: 81_821, specialVoucherSaving: 1_669, timeLeft: "1 Hour")
        let bare = Match(item: "Wireless Earbuds", afterVoucherPrice: 900, specialVoucherSaving: nil, timeLeft: nil)

        XCTAssertEqual(whole.summary, "iPhone 17 Pro Max is ₱81,821 after voucher, saving ₱1,669, ends in 1 Hour.")
        XCTAssertEqual(bare.summary, "Wireless Earbuds is ₱900 after voucher.")
    }

    func testTheBotsOwnAlarmIsReadyToRingWithoutASoundFile() {
        XCTAssertNoThrow(try macAlarm(sound: nil))
    }

    func testASoundFileNamedInTheConfigIsUsedAndOneThatCannotBePlayedIsRefused() {
        // A sound that ships with macOS stands in for the user's own file.
        XCTAssertNoThrow(try macAlarm(sound: URL(fileURLWithPath: "/System/Library/Sounds/Glass.aiff")))
        XCTAssertThrowsError(try macAlarm(sound: URL(fileURLWithPath: "/nowhere/siren.mp3"))) {
            XCTAssertEqual($0 as? AlarmError, .soundNotPlayable("/nowhere/siren.mp3"))
        }
    }
}
