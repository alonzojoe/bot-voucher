import Foundation

/// A screen iPhone Mirroring shows by itself when the phone is not being mirrored.
public enum ConnectionScreen: Equatable, CaseIterable {
    case timedOut
    case phoneNotFound
    case cameraInUse
    /// The window is empty for a few seconds while iPhone Mirroring connects.
    case empty

    /// The title the screen is known by, or what to call it when it has none.
    public var title: String {
        switch self {
        case .timedOut: "Timed Out"
        case .phoneNotFound: "iPhone Not Found"
        case .cameraInUse: "iPhone Camera in Use"
        case .empty: "an empty window"
        }
    }

    /// The text of the button that asks iPhone Mirroring to try again.
    var button: String? {
        switch self {
        case .timedOut: "Connect"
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

public enum ConnectError: LocalizedError, Equatable {
    case notAvailable(ConnectionScreen)

    public var errorDescription: String? {
        switch self {
        case .notAvailable(let screen): "iPhone Mirroring is not available. It is stuck on \(screen.title)."
        }
    }
}

/// Gets the phone back when iPhone Mirroring shows a connection screen, and gives up after three tries.
/// It returns once no known connection screen is showing. That is not proof the phone is showing, so the
/// caller still has to recognise what it sees.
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
