import Foundation

/// Time as the bot knows it. It is handed in, so tests need not wait.
public struct Time {
    /// Waits for a number of seconds.
    public var wait: (TimeInterval) async throws -> Void

    public init(wait: @escaping (TimeInterval) async throws -> Void) {
        self.wait = wait
    }

    public static let real = Time(wait: { try await Task.sleep(for: .seconds($0)) })
}
