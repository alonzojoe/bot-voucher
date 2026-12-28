import BotVoucher
import Foundation

let usage = """
    usage: bot-voucher <command>

      capture [file]   save a capture of the phone, to capture.png unless a file is named
    """

let arguments = Array(CommandLine.arguments.dropFirst())

do {
    switch arguments.first {
    case "capture":
        let file = URL(fileURLWithPath: arguments.dropFirst().first ?? "capture.png")
        try save(try await MirroringPhone().capture(), to: file)
        print("Saved \(file.path)")
    default:
        print(usage)
    }
} catch {
    FileHandle.standardError.write(Data("\(error.localizedDescription)\n".utf8))
    exit(1)
}
