import Foundation

/// Time as the bot knows it. It is handed in, so tests need not wait.
public struct Time {
    /// The time it is now.
    public var now: () -> Date
    /// Waits for a number of seconds.
    public var wait: (TimeInterval) async throws -> Void

    /// The calendar a time of day is worked out on.
    public var calendar: Calendar

    public init(
        now: @escaping () -> Date, wait: @escaping (TimeInterval) async throws -> Void, calendar: Calendar = .current
    ) {
        self.now = now
        self.wait = wait
        self.calendar = calendar
    }

    public static let real = Time(now: { Date() }, wait: { try await Task.sleep(for: .seconds($0)) })
}
