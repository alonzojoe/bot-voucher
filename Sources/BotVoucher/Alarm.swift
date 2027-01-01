import AppKit

/// Tells the user about a match, and returns once the user has answered.
public typealias Alarm = (Match) async -> Void

public enum AlarmError: LocalizedError, Equatable {
    case soundNotPlayable(String)

    public var errorDescription: String? {
        switch self {
        case .soundNotPlayable(let file): "The alarm sound \(file) cannot be played. Name another file, or leave it out."
        }
    }
}

/// How long the alarm rings when there is no keyboard to answer it from.
private let secondsToRingUnanswered = 60.0

/// The real alarm. It rings on the Mac until the user presses Return, and never touches the phone.
/// It rings the sound file when one is given, and the bot's own alarm sound otherwise.
/// A file that cannot be played is refused here, so it is found before a run and not at the first match.
/// A sound that does not start is said, so that it is in the run log and not only on a screen nobody watches.
public func macAlarm(sound file: URL?, say: @escaping (String) -> Void = { print($0) }) throws -> Alarm {
    guard let sound = file.map({ NSSound(contentsOf: $0, byReference: true) }) ?? NSSound(data: siren()) else {
        throw AlarmError.soundNotPlayable(file?.path ?? "of the bot")
    }
    sound.loops = true
    return { match in
        notify(match.summary)
        // A silent alarm must not pass for a ringing one.
        if !sound.play() { say("The alarm sound could not be played for \(match.item).") }
        print("Press Return to stop the alarm.")
        // A Return pressed earlier in the run is thrown away, so it cannot silence this alarm before it is heard.
        tcflush(STDIN_FILENO, TCIFLUSH)
        // Reading the keyboard blocks, so it is kept off the thread the rest of the bot runs on.
        let answered = await Task.detached { readLine() != nil }.value
        // With no keyboard to read, as when the run was started in the background, the alarm rings for a while
        // instead of stopping at once.
        if !answered { try? await Task.sleep(for: .seconds(secondsToRingUnanswered)) }
        sound.stop()
    }
}

/// Shows a notification on the Mac. A command line tool has no app to post one from, so macOS is asked to.
public func notify(_ text: String) {
    let ask = Process()
    ask.executableURL = URL(fileURLWithPath: "/usr/bin/osascript")
    // The text goes in as an argument, so nothing in a product name can be run as a script.
    ask.arguments = [
        "-e", "on run texts", "-e", "display notification (item 1 of texts) with title \"Bot Voucher\"", "-e", "end run",
        text,
    ]
    // The sound still rings when the notification cannot be shown, so a failure here is let go.
    try? ask.run()
}

/// The bot's own alarm sound: one second of two tones taking turns, made here so no sound file has to ship.
private func siren() -> Data {
    let rate = 44_100
    let samples = (0..<rate).map { at -> Int16 in
        let tone = (at * 4 / rate) % 2 == 0 ? 880.0 : 660.0
        return Int16(sin(2 * .pi * tone * Double(at) / Double(rate)) * 0.8 * Double(Int16.max))
    }
    // A WAV file is a short header and then the samples.
    var wav = Data()
    func put<Number: FixedWidthInteger>(_ number: Number) {
        withUnsafeBytes(of: number.littleEndian) { wav.append(contentsOf: $0) }
    }
    wav.append(contentsOf: "RIFF".utf8)
    put(UInt32(36 + samples.count * 2))
    wav.append(contentsOf: "WAVEfmt ".utf8)
    put(UInt32(16))
    put(UInt16(1))  // plain samples
    put(UInt16(1))  // one channel
    put(UInt32(rate))
    put(UInt32(rate * 2))
    put(UInt16(2))
    put(UInt16(16))
    wav.append(contentsOf: "data".utf8)
    put(UInt32(samples.count * 2))
    samples.forEach(put)
    return wav
}
