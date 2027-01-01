import Foundation

/// Why a run ended.
public enum Stop: Equatable {
    case timeIsUp
    case noTargetItemFound
    /// The phone did not show the screen named here three times in a row. It may be a verification screen.
    case notReadable(expected: String)

    /// The reason in words, for the terminal and the notification.
    public var reason: String {
        switch self {
        case .timeIsUp: "The time limit was reached."
        case .noTargetItemFound: "No target item of the watch list was found in the cart."
        case .notReadable(let expected):
            "The phone did not show \(expected) \(unreadableScreensToStop) times in a row. If Shopee is asking you to verify, that is yours to answer."
        }
    }
}

public enum RunError: LocalizedError, Equatable {
    case captureTooNarrow(Int)

    public var errorDescription: String? {
        switch self {
        case .captureTooNarrow(let width):
            "The capture is \(width) pixels wide, and prices are misread below \(narrowestReadableCapture). In iPhone Mirroring choose View, then Larger."
        }
    }
}

/// How long a matched item is left alone. A special voucher lasts 59 minutes, so the same one cannot ring twice.
private let secondsToRest: TimeInterval = 60 * 60

/// A screen that cannot be read once may still be loading. Three in a row is something the user has to see.
private let unreadableScreensToStop = 3

/// A run: passes round the watch list, with the alarm on every match, until a stop.
/// What happens on each pass is said in one line, for the user to read along.
public func run(
    _ config: Config, on phone: Phone, time: Time, alarm: Alarm, say: (String) -> Void
) async throws -> Stop {
    // Worked out the moment the run is started. Worked out after the phone is got back, which can take half a
    // minute, a start time that is seconds away could have passed and be taken to mean tomorrow.
    let start = config.startTime.map { $0.next(after: time.now(), on: time.calendar) }

    // A connection screen is as wide as the window too, but it is the phone's screen that has to be read.
    try await connect(phone, time: time, say: say)
    let width = try await phone.capture().width
    guard width >= narrowestReadableCapture else { throw RunError.captureTooNarrow(width) }

    if let startTime = config.startTime, let start, time.now() < start {
        // The phone is looked for before the wait, so that a phone that is not there is found now and not at
        // the start time. One that drops during the wait is got back by the first pass.
        say("Waiting until \(startTime) to start watching, which is in \(inHoursAndMinutes(start.timeIntervalSince(time.now()))).")
        // A minute at a time, reading the clock again each time. One long wait would not notice a clock that
        // was set, and after a night with the lid closed nothing would say how late the run is.
        while time.now() < start { try await time.wait(min(start.timeIntervalSince(time.now()), 60)) }
        // Its time in the run log shows whether the run started on time.
        say("The start time has come.")
    }

    let end = time.now().addingTimeInterval(config.timeLimitMinutes * 60)
    var restsUntil: [String: Date] = [:]
    let places = CartPlaces()
    var unreadable = 0
    while true {
        var notFound = 0
        for item in config.watchList {
            guard time.now() < end else { return .timeIsUp }
            if time.now() >= restsUntil[item.item] ?? .distantPast {
                var notShown: String?
                // A match is said before the alarm rings, so that its line carries the time it was found and is
                // in the run log even if the run is stopped while the alarm rings.
                let ring: Alarm = { match in
                    say("Match. \(match.summary)")
                    await alarm(match)
                }
                switch try await pass(for: item, on: phone, time: time, alarm: ring, remembering: places, say: say) {
                case .verdict(.match):
                    restsUntil[item.item] = time.now().addingTimeInterval(secondsToRest)
                    say("The alarm was answered. \(item.item) is left alone for \(Int(secondsToRest / 60)) minutes now.")
                case .verdict(.noMatch(let price, let saving)):
                    say(noMatch(item.item, afterVoucherPrice: price, specialVoucherSaving: saving))
                case .verdict(.readsDiffer):
                    notShown = "the same amounts twice on the product page of \(item.item)"
                case .notFound:
                    notFound += 1
                    say("\(item.item) was not found within \(screensToLook) screens of the top of the cart. Move it up, for example by adding it again.")
                case .notReadable(let expected):
                    notShown = expected
                }
                if let notShown {
                    unreadable += 1
                    say("The phone did not show \(notShown), so \(item.item) is left for the next pass.")
                    guard unreadable < unreadableScreensToStop else { return .notReadable(expected: notShown) }
                } else {
                    unreadable = 0
                }
            }
            try await time.wait(config.secondsBetweenPasses)
        }
        // With nothing to watch, going on would only scroll the cart for the rest of the time limit.
        if notFound == config.watchList.count { return .noTargetItemFound }
    }
}

/// What a product page that is no match showed, in one line.
public func noMatch(_ item: String, afterVoucherPrice: Int?, specialVoucherSaving: Int?) -> String {
    let price = afterVoucherPrice.map { "\(inPesos($0)) after voucher" } ?? "no after-voucher price"
    let saving = specialVoucherSaving.map { ", special voucher saving \(inPesos($0))" } ?? ""
    return "\(item) is no match: \(price)\(saving)."
}

/// How long a wait is, as a person would say it. Part of a minute counts as a whole one.
func inHoursAndMinutes(_ seconds: TimeInterval) -> String {
    let minutes = Int((seconds / 60).rounded(.up))
    func counted(_ count: Int, _ unit: String) -> String { "\(count) \(unit)\(count == 1 ? "" : "s")" }
    return [(minutes / 60, "hour"), (minutes % 60, "minute")].filter { $0.0 > 0 }.map { counted($0.0, $0.1) }
        .joined(separator: " and ")
}
