import BotVoucher
import Foundation

let usage = """
    usage: bot-voucher <command>

      capture [file]   save a capture of the phone, to capture.png unless a file is named
      inspect [file]   print the text the bot reads and where, on the phone or in a saved capture
      tap <x> <y>      send a tap, as fractions of the mirroring window from 0 to 1 from its top left
    """

let arguments = Array(CommandLine.arguments.dropFirst())

do {
    switch arguments.first {
    case "capture":
        let file = URL(fileURLWithPath: arguments.dropFirst().first ?? "capture.png")
        try save(try await MirroringPhone().capture(), to: file)
        print("Saved \(file.path)")
    case "inspect":
        let saved = try arguments.dropFirst().first.map { try loadCapture(from: URL(fileURLWithPath: $0)) }
        let phone: Phone = saved.map { RecordedPhone(captures: [$0]) } ?? MirroringPhone()
        for label in try labels(in: try await phone.capture()) {
            print(String(format: "%.2f %.2f  %@", label.center.x, label.center.y, label.text))
        }
    case "tap":
        guard arguments.count == 3, let x = Double(arguments[1]), let y = Double(arguments[2]),
            (0...1).contains(x), (0...1).contains(y)
        else {
            print(usage)
            exit(2)
        }
        try await MirroringPhone().tap(CGPoint(x: x, y: y))
        print("Sent a tap to \(x), \(y). Take a capture to see whether it landed.")
    default:
        print(usage)
    }
} catch {
    FileHandle.standardError.write(Data("\(error.localizedDescription)\n".utf8))
    exit(1)
}
