import Foundation

/// Time as the bot knows it. It is handed in, so tests need not wait.
public struct Time {
    /// The time it is now.
    public var now: () -> Date
    /// Waits for a number of seconds.
    public var wait: (TimeInterval) async throws -> Void

    public init(now: @escaping () -> Date, wait: @escaping (TimeInterval) async throws -> Void) {
        self.now = now
        self.wait = wait
    }

    public static let real = Time(now: { Date() }, wait: { try await Task.sleep(for: .seconds($0)) })
}
