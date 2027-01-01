import Foundation

/// A screen iPhone Mirroring shows by itself when the phone is not being mirrored.
public enum ConnectionScreen: Equatable, CaseIterable {
    case timedOut
    case phoneNotFound
    case cameraInUse
    case unlockPhone
    case phoneInUse
    /// The window is empty for a few seconds while iPhone Mirroring connects.
    case empty

    /// The title the screen is recognised by on a capture. The empty window has none.
    var title: String? {
        switch self {
        case .timedOut: "Timed Out"
        case .phoneNotFound: "iPhone Not Found"
        case .cameraInUse: "iPhone Camera in Use"
        case .unlockPhone: "Unlock Your iPhone"
        case .phoneInUse: "iPhone in Use"
        case .empty: nil
        }
    }

    /// What to call the screen in a message.
    public var name: String { title ?? "an empty window" }

    /// The text of the button that asks iPhone Mirroring to try again.
    var button: String? {
        switch self {
        case .timedOut, .unlockPhone, .phoneInUse: "Connect"
        case .phoneNotFound: "Try Again"
        // iPhone Mirroring connects by itself once the camera is free.
        case .cameraInUse, .empty: nil
        }
    }

    // shortcut: only the connection screens seen so far are known, add a title here when a new one shows up
    init?(among labels: [Label]) {
        if labels.isEmpty {
            self = .empty
        } else if let screen = Self.allCases.first(where: { screen in labels.contains { $0.text == screen.title } }) {
            self = screen
        } else {
            return nil
        }
    }
}

/// A guess until a real reconnect has been timed.
private let secondsBetweenTries: TimeInterval = 8

public enum ConnectError: LocalizedError, Equatable {
    case notAvailable(ConnectionScreen)

    public var errorDescription: String? {
        switch self {
        case .notAvailable(let screen): "iPhone Mirroring is not available. It is stuck on \(screen.name)."
        }
    }
}

/// Gets the phone back when iPhone Mirroring shows a connection screen, and gives up after three tries.
/// It returns once no known connection screen is showing. That is not proof the phone is showing, so the
/// caller still has to recognise what it sees. Each try and how it ended is said, for the terminal and the run log.
public func connect(_ phone: Phone, time: Time, say: (String) -> Void = { _ in }) async throws {
    let tries = 3
    for used in 0...tries {
        let seen = try labels(in: try await phone.capture())
        guard let screen = ConnectionScreen(among: seen) else {
            // A phone that was showing all along is not worth a line.
            if used > 0 { say("The connection screen is gone.") }
            return
        }
        guard used < tries else {
            say("iPhone Mirroring still shows \(screen.name) after \(tries) tries.")
            throw ConnectError.notAvailable(screen)
        }
        // Tap the button where its text was read, since its place differs from screen to screen.
        if let button = seen.first(where: { $0.text == screen.button }) {
            try await phone.tap(button.center)
            say("iPhone Mirroring shows \(screen.name). Tapped \(button.text), try \(used + 1) of \(tries).")
        } else {
            say("iPhone Mirroring shows \(screen.name). Waiting for it, try \(used + 1) of \(tries).")
        }
        try await time.wait(secondsBetweenTries)
    }
}
