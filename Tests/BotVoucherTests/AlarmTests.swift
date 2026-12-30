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
}
