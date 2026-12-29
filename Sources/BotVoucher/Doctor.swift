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
    // The bot only knows the connection screens, so this is all it can honestly say about the phone.
    let name = "No connection screen is showing"
    do {
        let capture = try await phone.capture()
        let screen = ConnectionScreen(among: try labels(in: capture))
        return [
            Check(
                name, passed: screen == nil,
                advice: "iPhone Mirroring shows \(screen?.name ?? ""). Run the connect command, or bring the phone near and lock it."
            ),
            // Shown, not judged: what is big enough to read is not known until real Shopee captures exist.
            Check("The capture is \(capture.width) by \(capture.height) pixels", passed: true, advice: ""),
        ]
    } catch {
        // Doctor is for finding what is wrong, so a capture that fails is a finding and not a crash.
        return [Check(name, passed: false, advice: error.localizedDescription)]
    }
}
