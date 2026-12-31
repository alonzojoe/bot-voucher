import Foundation

/// Why a run ended.
public enum Stop: Equatable {
    case timeIsUp
    case noTargetItemFound
    /// The phone did not show the screen named here three times in a row. It may be a verification screen.
    case notReadable(expected: String)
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
    let end = time.now().addingTimeInterval(config.timeLimitMinutes * 60)
    var restsUntil: [String: Date] = [:]
    var unreadable = 0
    while true {
        var notFound = 0
        for item in config.watchList {
            guard time.now() < end else { return .timeIsUp }
            if time.now() >= restsUntil[item.item] ?? .distantPast {
                let result = try await pass(for: item, on: phone, time: time, alarm: alarm)
                var notShown: String?
                switch result {
                case .verdict(.readsDiffer):
                    notShown = "the same amounts twice on the product page of \(item.item)"
                case .notReadable(let expected):
                    notShown = expected
                default:
                    unreadable = 0
                }
                if let notShown {
                    unreadable += 1
                    say("The phone did not show \(notShown), so nothing more was tapped.")
                    guard unreadable < unreadableScreensToStop else { return .notReadable(expected: notShown) }
                }
                switch result {
                case .verdict(.match(let match)):
                    restsUntil[item.item] = time.now().addingTimeInterval(secondsToRest)
                    say("Match. \(match.summary) It is left alone for an hour now.")
                case .verdict(.noMatch(let price, let saving)):
                    let shown = price.map { "\(inPesos($0)) after voucher" } ?? "no after-voucher price"
                    let off = saving.map { ", special voucher saving \(inPesos($0))" } ?? ""
                    say("\(item.item) is no match: \(shown)\(off).")
                case .notFound:
                    notFound += 1
                    say("\(item.item) was not found within ten screens of the top of the cart. Move it up, for example by adding it again.")
                default:
                    break
                }
            }
            try await time.wait(config.secondsBetweenPasses)
        }
        // With nothing to watch, going on would only scroll the cart for the rest of the time limit.
        if notFound == config.watchList.count { return .noTargetItemFound }
    }
}
