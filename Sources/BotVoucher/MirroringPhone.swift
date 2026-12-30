import AppKit
import ScreenCaptureKit

public enum PhoneError: LocalizedError, Equatable {
    case mirroringNotOpen
    case screenRecordingNotAllowed
    case accessibilityNotAllowed
    case tapNotSent

    public var errorDescription: String? {
        switch self {
        case .tapNotSent:
            "macOS would not make the click, so nothing was tapped."
        case .accessibilityNotAllowed:
            "Accessibility is not allowed for this terminal. Allow it in System Settings, Privacy & Security, Accessibility, then start the terminal again."
        case .mirroringNotOpen:
            "iPhone Mirroring is not open, or its window is minimised or on another desktop. Bring its window up, connect the phone, and try again."
        case .screenRecordingNotAllowed:
            "Screen Recording is not allowed for this terminal. Allow it in System Settings, Privacy & Security, Screen & System Audio Recording, then start the terminal again."
        }
    }
}

/// The user's iPhone, seen and tapped through the iPhone Mirroring window.
public struct MirroringPhone: Phone {
    public init() {}

    private var app: NSRunningApplication? {
        NSRunningApplication.runningApplications(withBundleIdentifier: "com.apple.ScreenContinuity").first
    }

    /// The mirroring window's id and its frame on screen, in points from the top left.
    func window() throws -> (id: CGWindowID, frame: CGRect) {
        let all = CGWindowListCopyWindowInfo([.optionOnScreenOnly, .excludeDesktopElements], kCGNullWindowID)
        let windows = (all as? [[String: Any]] ?? []).compactMap { info -> (id: CGWindowID, frame: CGRect)? in
            guard let app, info[kCGWindowOwnerPID as String] as? pid_t == app.processIdentifier,
                info[kCGWindowLayer as String] as? Int == 0,
                let id = info[kCGWindowNumber as String] as? CGWindowID,
                let bounds = info[kCGWindowBounds as String] as? NSDictionary,
                let frame = CGRect(dictionaryRepresentation: bounds)
            else { return nil }
            return (id, frame)
        }
        // The app can own small helper windows; the phone is the biggest one.
        guard let phone = windows.max(by: { $0.frame.width * $0.frame.height < $1.frame.width * $1.frame.height })
        else { throw PhoneError.mirroringNotOpen }
        return phone
    }

    /// What a run needs from macOS before the phone can be seen or tapped, for doctor.
    public func systemChecks() -> [Check] {
        [
            Check(
                "iPhone Mirroring is open", passed: (try? window()) != nil,
                advice: PhoneError.mirroringNotOpen.localizedDescription),
            // Preflight only asks, so doctor does not make macOS prompt here.
            Check(
                "Screen Recording is allowed", passed: CGPreflightScreenCaptureAccess(),
                advice: PhoneError.screenRecordingNotAllowed.localizedDescription),
            Check(
                "Accessibility is allowed", passed: AXIsProcessTrusted(),
                advice: PhoneError.accessibilityNotAllowed.localizedDescription),
        ]
    }

    public func capture() async throws -> CGImage {
        // Asking makes macOS show its prompt the first time.
        guard CGPreflightScreenCaptureAccess() || CGRequestScreenCaptureAccess() else {
            throw PhoneError.screenRecordingNotAllowed
        }
        let id = try window().id
        let content = try await SCShareableContent.excludingDesktopWindows(false, onScreenWindowsOnly: true)
        guard let window = content.windows.first(where: { $0.windowID == id }) else {
            throw PhoneError.mirroringNotOpen
        }
        let filter = SCContentFilter(desktopIndependentWindow: window)
        let settings = SCStreamConfiguration()
        settings.width = Int(filter.contentRect.width * CGFloat(filter.pointPixelScale))
        settings.height = Int(filter.contentRect.height * CGFloat(filter.pointPixelScale))
        settings.showsCursor = false
        return try await SCScreenshotManager.captureImage(contentFilter: filter, configuration: settings)
    }

    /// Clicks with the real mouse pointer, so the window has to be in front and the pointer moves.
    public func tap(_ point: CGPoint) async throws {
        guard AXIsProcessTrusted() else { throw PhoneError.accessibilityNotAllowed }
        let frame = try window().frame
        app?.activate()
        try await Task.sleep(for: .milliseconds(300))
        // A fraction of 1 would land one point past the window, so stay inside it.
        let spot = CGPoint(
            x: min(frame.minX + point.x * frame.width, frame.maxX - 1),
            y: min(frame.minY + point.y * frame.height, frame.maxY - 1))
        for step in [CGEventType.mouseMoved, .leftMouseDown, .leftMouseUp] {
            guard
                let click = CGEvent(
                    mouseEventSource: nil, mouseType: step, mouseCursorPosition: spot, mouseButton: .left)
            else { throw PhoneError.tapNotSent }
            click.post(tap: .cghidEventTap)
            try await Task.sleep(for: .milliseconds(80))
        }
    }

    public func scroll(by screens: Double) async throws {
        guard AXIsProcessTrusted() else { throw PhoneError.accessibilityNotAllowed }
        let frame = try window().frame
        app?.activate()
        try await Task.sleep(for: .milliseconds(300))
        // The wheel scrolls whatever is under the pointer, so the pointer goes to the middle of the phone first.
        let middle = CGPoint(x: frame.midX, y: frame.midY)
        guard let move = CGEvent(mouseEventSource: nil, mouseType: .mouseMoved, mouseCursorPosition: middle, mouseButton: .left)
        else { throw PhoneError.tapNotSent }
        move.post(tap: .cghidEventTap)
        try await Task.sleep(for: .milliseconds(150))
        // On the real phone a wheel turn of 360 pixels moved a page by about 340, so a pixel is taken for a pixel.
        // Small turns are sent one after another, the way a hand turns a wheel.
        var left = Int32(abs(screens) * frame.height)
        while left > 0 {
            let turn = min(left, 60)
            // A wheel turn below zero moves the page up, which shows what is further down.
            guard let wheel = CGEvent(
                scrollWheelEvent2Source: nil, units: .pixel, wheelCount: 1, wheel1: screens > 0 ? -turn : turn, wheel2: 0, wheel3: 0)
            else { throw PhoneError.tapNotSent }
            wheel.post(tap: .cghidEventTap)
            left -= turn
            try await Task.sleep(for: .milliseconds(15))
        }
    }
}
