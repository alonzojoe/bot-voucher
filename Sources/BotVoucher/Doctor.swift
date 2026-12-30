import CoreGraphics
import Foundation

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

/// A saving was misread on a capture 318 pixels wide, and read the same three times in a row at 410.
public let narrowestReadableCapture = 400

/// What doctor finds by looking at the phone.
public func findings(on phone: Phone) async -> [Check] {
    do {
        let capture = try await phone.capture()
        let screen = ConnectionScreen(among: try labels(in: capture))
        return [
            // The bot only knows the connection screens, so this is all it can honestly say about the phone.
            Check(
                "No connection screen is showing", passed: screen == nil,
                advice: "iPhone Mirroring shows \(screen?.name ?? ""). Run the connect command, or bring the phone near and lock it."
            ),
            Check(
                "The capture is wide enough to read", passed: capture.width >= narrowestReadableCapture,
                advice: "The capture is \(capture.width) pixels wide, and prices are misread below \(narrowestReadableCapture). In iPhone Mirroring choose View, then Larger."
            ),
        ]
    } catch {
        // Doctor is for finding what is wrong, so a capture that fails is a finding and not a crash.
        // It gets its own name, because nothing was looked at and no connection screen was seen.
        return [
            Check(
                "The phone could be looked at", passed: false,
                advice: "Nothing was captured. \(error.localizedDescription)")
        ]
    }
}

/// Whether the alarm could be heard. macOS is asked, so this is checked by hand and not by a test.
public func soundCheck() -> Check {
    let silent = NSAppleScript(
        source: "set sound to get volume settings\nreturn (output muted of sound) or (output volume of sound is 0)")?
        .executeAndReturnError(nil).booleanValue
    return Check(
        "The Mac's sound is on", passed: silent != true,
        advice: "The Mac is muted or its volume is at zero, so the alarm would be silent. Turn the sound up.")
}
