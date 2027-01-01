import Foundation

/// Adds a line to the run log: the date and time, and what happened.
public func log(_ text: String, to file: URL, at now: Date, in zone: TimeZone = .current) throws {
    let stamp = DateFormatter()
    stamp.dateFormat = "yyyy-MM-dd HH:mm:ss"
    // A fixed locale, so the line reads the same whatever the Mac's own date format is.
    stamp.locale = Locale(identifier: "en_US_POSIX")
    stamp.timeZone = zone
    try "\(stamp.string(from: now))  \(text)\n".write(to: file, atomically: true, encoding: .utf8)
}
