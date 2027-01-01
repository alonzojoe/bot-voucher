import Foundation

public enum RunLogError: LocalizedError, Equatable {
    case cannotBeWritten(String)

    public var errorDescription: String? {
        switch self {
        case .cannotBeWritten(let file): "The run log \(file) cannot be written. Check that its folder is there and can be written to."
        }
    }
}

/// Adds a line to the end of the run log: the date and time, and what happened.
public func log(_ text: String, to file: URL, at now: Date, in zone: TimeZone = .current) throws {
    let stamp = DateFormatter()
    stamp.dateFormat = "yyyy-MM-dd HH:mm:ss"
    // A fixed locale, so the line reads the same whatever the Mac's own date format is.
    stamp.locale = Locale(identifier: "en_US_POSIX")
    stamp.timeZone = zone
    var line = "\(stamp.string(from: now))  \(text)\n"
    // A file that was cut short gets its line ended first, so two lines never run into one.
    if let text = try? String(contentsOf: file, encoding: .utf8), !text.isEmpty, !text.hasSuffix("\n") { line = "\n" + line }
    // The file is opened for adding only. Lines are never overwritten, also when a run and the connect
    // command write to the same run log at once, and earlier runs stay in the file.
    let opened = open(file.path, O_WRONLY | O_APPEND | O_CREAT, 0o644)
    guard opened >= 0 else { throw RunLogError.cannotBeWritten(file.path) }
    let end = FileHandle(fileDescriptor: opened, closeOnDealloc: true)
    do {
        try end.write(contentsOf: Data(line.utf8))
    } catch {
        throw RunLogError.cannotBeWritten(file.path)
    }
}
