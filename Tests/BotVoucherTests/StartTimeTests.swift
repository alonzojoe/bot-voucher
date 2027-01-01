import BotVoucher
import XCTest

final class StartTimeTests: XCTestCase {
    /// Noon on 1 January 2027, on a calendar that does not depend on where the tests run.
    private let noon = Date(timeIntervalSince1970: 1_798_804_800)

    func testAStartTimeLaterTodayComesToday() {
        let next = TimeOfDay(hour: 23, minute: 59, second: 0).next(after: noon, on: utcCalendar)

        XCTAssertEqual(next.timeIntervalSince(noon), 11 * 3600 + 59 * 60)
    }
}

let utcCalendar: Calendar = {
    var calendar = Calendar(identifier: .gregorian)
    calendar.timeZone = TimeZone(identifier: "UTC")!
    return calendar
}()
