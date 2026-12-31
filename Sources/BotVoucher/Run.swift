import Foundation

/// Why a run ended.
public enum Stop: Equatable {
    case timeIsUp
    case noTargetItemFound
}

/// How long a matched item is left alone. A special voucher lasts 59 minutes, so the same one cannot ring twice.
private let secondsToRest: TimeInterval = 60 * 60

/// A run: passes round the watch list, with the alarm on every match, until a stop.
/// What happens on each pass is said in one line, for the user to read along.
public func run(
    _ config: Config, on phone: Phone, time: Time, alarm: Alarm, say: (String) -> Void
) async throws -> Stop {
    let end = time.now().addingTimeInterval(config.timeLimitMinutes * 60)
    var restsUntil: [String: Date] = [:]
    while true {
        var notFound = 0
        for item in config.watchList {
            guard time.now() < end else { return .timeIsUp }
            if time.now() >= restsUntil[item.item] ?? .distantPast {
                switch try await pass(for: item, on: phone, time: time, alarm: alarm) {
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
