import Foundation

/// Why a run ended.
public enum Stop: Equatable {
    case timeIsUp
}

/// A run: passes round the watch list, with the alarm on every match, until a stop.
/// What happens on each pass is said in one line, for the user to read along.
public func run(
    _ config: Config, on phone: Phone, time: Time, alarm: Alarm, say: (String) -> Void
) async throws -> Stop {
    let end = time.now().addingTimeInterval(config.timeLimitMinutes * 60)
    while true {
        for item in config.watchList {
            guard time.now() < end else { return .timeIsUp }
            _ = try await pass(for: item, on: phone, time: time, alarm: alarm)
            try await time.wait(config.secondsBetweenPasses)
        }
    }
}
