import AppKit

/// Tells the user about a match, and returns once the user has answered.
public typealias Alarm = (Match) async -> Void

/// The real alarm. It rings on the Mac until the user presses Return, and never touches the phone.
public func macAlarm(sound file: URL?) throws -> Alarm {
    let sound = NSSound(data: siren())!
    sound.loops = true
    return { match in
        sound.play()
        print("\(match.summary)\nPress Return to stop the alarm.")
        // Reading the keyboard blocks, so it is kept off the thread the rest of the bot runs on.
        _ = await Task.detached { readLine() }.value
        sound.stop()
    }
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
