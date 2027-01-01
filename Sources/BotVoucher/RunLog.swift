import Foundation

/// Adds a line to the end of the run log: the date and time, and what happened.
public func log(_ text: String, to file: URL, at now: Date, in zone: TimeZone = .current) throws {
    let stamp = DateFormatter()
    stamp.dateFormat = "yyyy-MM-dd HH:mm:ss"
    // A fixed locale, so the line reads the same whatever the Mac's own date format is.
    stamp.locale = Locale(identifier: "en_US_POSIX")
    stamp.timeZone = zone
    let line = Data("\(stamp.string(from: now))  \(text)\n".utf8)
    // Lines are only ever added, so that earlier runs stay in the file.
    guard FileManager.default.fileExists(atPath: file.path) else { return try line.write(to: file) }
    let end = try FileHandle(forWritingTo: file)
    defer { try? end.close() }
    try end.seekToEnd()
    try end.write(contentsOf: line)
}
