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

/// What doctor found by looking at the phone.
public struct PhoneFindings: Equatable {
    public let check: Check
    /// Shown as it is and never judged: what is big enough to read is not known until real Shopee captures exist.
    public let captureSize: String?
}

public func findings(on phone: Phone) async -> PhoneFindings {
    do {
        let capture = try await phone.capture()
        let screen = ConnectionScreen(among: try labels(in: capture))
        return PhoneFindings(
            // The bot only knows the connection screens, so this is all it can honestly say about the phone.
            check: Check(
                "No connection screen is showing", passed: screen == nil,
                advice: "iPhone Mirroring shows \(screen?.name ?? ""). Run the connect command, or bring the phone near and lock it."
            ),
            captureSize: "\(capture.width) by \(capture.height) pixels")
    } catch {
        // Doctor is for finding what is wrong, so a capture that fails is a finding and not a crash.
        // It gets its own name, because nothing was looked at and no connection screen was seen.
        return PhoneFindings(
            check: Check(
                "The phone could be looked at", passed: false,
                advice: "Nothing was captured. \(error.localizedDescription)"),
            captureSize: nil)
    }
}
