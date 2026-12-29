import Foundation

/// A screen iPhone Mirroring shows by itself when the phone is not being mirrored.
public enum ConnectionScreen: String, Equatable {
    case timedOut = "Timed Out"
    case phoneNotFound = "iPhone Not Found"

    /// The text of the button that asks iPhone Mirroring to try again.
    var button: String? {
        switch self {
        case .timedOut: "Connect"
        case .phoneNotFound: "Try Again"
        }
    }

    // shortcut: only the connection screens seen so far are known, add a title here when a new one shows up
    init?(among labels: [Label]) {
        guard let screen = labels.lazy.compactMap({ ConnectionScreen(rawValue: $0.text) }).first else { return nil }
        self = screen
    }
}

public enum ConnectError: LocalizedError, Equatable {
    case notAvailable(ConnectionScreen)

    public var errorDescription: String? {
        switch self {
        case .notAvailable(let screen): "iPhone Mirroring is not available. It is stuck on \(screen.rawValue)."
        }
    }
}

/// Gets the phone back when iPhone Mirroring shows a connection screen. Returns once the phone is showing,
/// and gives up after three tries.
public func connect(_ phone: Phone, time: Time) async throws {
    for tries in 0...3 {
        let seen = try labels(in: try await phone.capture())
        guard let screen = ConnectionScreen(among: seen) else { return }
        guard tries < 3 else { throw ConnectError.notAvailable(screen) }
        // Tap the button where its text was read, since its place differs from screen to screen.
        if let button = seen.first(where: { $0.text == screen.button }) {
            try await phone.tap(button.center)
        }
        // A guess until a real reconnect has been timed.
        try await time.wait(8)
    }
}
