import AppKit
import ScreenCaptureKit

public enum PhoneError: LocalizedError, Equatable {
    case mirroringNotOpen
    case screenRecordingNotAllowed

    public var errorDescription: String? {
        switch self {
        case .mirroringNotOpen:
            "iPhone Mirroring is not open. Open it, connect the phone, and try again."
        case .screenRecordingNotAllowed:
            "Screen Recording is not allowed for this terminal. Allow it in System Settings, Privacy & Security, Screen & System Audio Recording, then start the terminal again."
        }
    }
}

/// The user's iPhone, seen and tapped through the iPhone Mirroring window.
public struct MirroringPhone {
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
        let size = SCStreamConfiguration()
        size.width = Int(filter.contentRect.width * CGFloat(filter.pointPixelScale))
        size.height = Int(filter.contentRect.height * CGFloat(filter.pointPixelScale))
        size.showsCursor = false
        return try await SCScreenshotManager.captureImage(contentFilter: filter, configuration: size)
    }
}
