import BotVoucher
import Foundation

let usage = """
    usage: bot-voucher <command>

      capture [file]   save a capture of the phone, to capture.png unless a file is named
      tap <x> <y>      tap a point on the phone, as fractions from 0 to 1 from the top left
    """

let arguments = Array(CommandLine.arguments.dropFirst())

do {
    switch arguments.first {
    case "capture":
        let file = URL(fileURLWithPath: arguments.dropFirst().first ?? "capture.png")
        try save(try await MirroringPhone().capture(), to: file)
        print("Saved \(file.path)")
    case "tap":
        guard arguments.count == 3, let x = Double(arguments[1]), let y = Double(arguments[2]),
            (0...1).contains(x), (0...1).contains(y)
        else {
            print(usage)
            exit(2)
        }
        try await MirroringPhone().tap(CGPoint(x: x, y: y))
        print("Tapped \(x), \(y)")
    default:
        print(usage)
    }
} catch {
    FileHandle.standardError.write(Data("\(error.localizedDescription)\n".utf8))
    exit(1)
}
