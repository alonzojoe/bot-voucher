import Foundation

/// A time of day in 24 hour form, as a start time is written.
public struct TimeOfDay: Equatable, CustomStringConvertible {
    public let hour: Int
    public let minute: Int
    public let second: Int

    public init(hour: Int, minute: Int, second: Int) {
        self.hour = hour
        self.minute = minute
        self.second = second
    }

    /// Reads hours and minutes, with or without seconds, such as 23:59 or 23:59:30.
    public init?(_ text: String) {
        let parts = text.split(separator: ":", omittingEmptySubsequences: false).map { Int($0) }
        guard (2...3).contains(parts.count), let hour = parts[0], let minute = parts[1], let second = parts.count == 3 ? parts[2] : 0,
            (0...23).contains(hour), (0...59).contains(minute), (0...59).contains(second)
        else { return nil }
        self.init(hour: hour, minute: minute, second: second)
    }

    public var description: String { String(format: "%02d:%02d:%02d", hour, minute, second) }

    /// The next moment this time of day comes. One that has passed today comes tomorrow.
    public func next(after now: Date, on calendar: Calendar) -> Date {
        // The calendar finds the next time the clock shows this, today or tomorrow, also across a change of the clocks.
        calendar.nextDate(
            after: now, matching: DateComponents(hour: hour, minute: minute, second: second), matchingPolicy: .nextTime) ?? now
    }
}
