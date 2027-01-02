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

    /// Reads hours and minutes, with or without seconds, two digits each, such as 23:59 or 07:05:30.
    public init?(_ text: String) {
        // Each part is two digits and nothing else, so that a slip such as 07:5 is refused and not read as 07:05.
        let parts = text.split(separator: ":", omittingEmptySubsequences: false)
        guard (2...3).contains(parts.count), parts.allSatisfy({ $0.count == 2 && $0.allSatisfy { $0.isASCII && $0.isNumber } })
        else { return nil }
        let numbers = parts.compactMap { Int($0) }
        let (hour, minute, second) = (numbers[0], numbers[1], numbers.count == 3 ? numbers[2] : 0)
        guard (0...23).contains(hour), (0...59).contains(minute), (0...59).contains(second) else { return nil }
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
