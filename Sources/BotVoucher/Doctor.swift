import CoreGraphics

/// One thing doctor looked at, and what to do when it is not right.
public struct Check: Equatable {
    public let name: String
    public let passed: Bool
    /// What the user can do about it. Only a failed check has advice.
    public let advice: String?

    init(_ name: String, passed: Bool, advice: String) {
        self.name = name
        self.passed = passed
        self.advice = passed ? nil : advice
    }
}

/// What doctor can tell from looking at the phone.
public func checks(on phone: Phone) async -> [Check] {
    let screen = try? ConnectionScreen(among: labels(in: await phone.capture()))
    return [
        // The bot only knows the connection screens, so this is all it can honestly say about the phone.
        Check(
            "No connection screen is showing", passed: screen == nil,
            advice: "iPhone Mirroring shows \(screen?.name ?? ""). Run the connect command, or bring the phone near and lock it."
        )
    ]
}
