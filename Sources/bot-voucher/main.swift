import BotVoucher
import Foundation

let usage = """
    usage: bot-voucher <command>

      capture [file]   save a capture of the phone, to capture.png unless a file is named
      connect          get the phone back when iPhone Mirroring shows a connection screen
      doctor           check everything a run needs, and say how to fix what is wrong
      inspect [file]   print the text the bot reads and where, on the phone or in a saved capture
      match <config> [file]
                       say whether the product page on the phone, or in a saved capture, is a match
                       for its target item in the config, and ring the alarm when it is
      redact <capture> <saved> [--words <text>]... [--area <x,y,width,height>]...
                       save a copy of a capture with the words and areas covered in black
      run <config>     watch the items in the config's watch list, and ring the alarm on every match
      scroll <screens> scroll the phone by a number of screens, below zero to go back up
      tap <x> <y>      send a tap, as fractions of the mirroring window from 0 to 1 from its top left
    """

let arguments = Array(CommandLine.arguments.dropFirst())

do {
    switch arguments.first {
    case "capture":
        let file = URL(fileURLWithPath: arguments.dropFirst().first ?? "capture.png")
        try save(try await MirroringPhone().capture(), to: file)
        print("Saved \(file.path)")
    case "match":
        guard (2...3).contains(arguments.count) else {
            print(usage)
            exit(2)
        }
        let config = try Config(file: URL(fileURLWithPath: arguments[1]))
        let alarm = try macAlarm(sound: config.alarmSound.map { URL(fileURLWithPath: $0) })
        let saved = try arguments.dropFirst(2).first.map { try loadCapture(from: URL(fileURLWithPath: $0)) }
        let phone: Phone = saved.map { RecordedPhone(captures: [$0]) } ?? MirroringPhone()
        let seen = try labels(in: try await phone.capture())
        guard let item = config.watchList.first(where: { $0.name(among: seen) != nil }) else {
            FileHandle.standardError.write(Data("No target item of the watch list is named on this screen.\n".utf8))
            exit(1)
        }
        switch try await verdict(for: item, on: phone, time: .real) {
        case .match(let match):
            print("Match. \(match.summary)")
            await alarm(match)
        case .noMatch(let price, let saving):
            print(noMatch(item.item, afterVoucherPrice: price, specialVoucherSaving: saving))
        case .readsDiffer:
            print("Two reads of the page gave different amounts, so nothing is said about \(item.item).")
        }
    case "connect":
        let phone = MirroringPhone()
        let file = URL(fileURLWithPath: defaultRunLog)
        let say: (String) -> Void = {
            print($0)
            // The terminal already has the line, so a run log that cannot be written does not stop connect.
            try? log($0, to: file, at: Date())
        }
        do {
            try await connect(phone, time: .real, say: say)
            // Connect only knows the connection screens, so say what is there instead of claiming it is the phone.
            let reads = try labels(in: try await phone.capture()).prefix(3).map(\.text).joined(separator: ", ")
            say("No connection screen is showing. The window reads: \(reads)")
        } catch {
            try? log("Connect ended on an error. \(error.localizedDescription)", to: file, at: Date())
            throw error
        }
    case "doctor":
        let phone = MirroringPhone()
        let found = phone.systemChecks() + (await findings(on: phone)) + [soundCheck()]
        for check in found {
            print("\(check.passed ? "ok  " : "FAIL")  \(check.name)")
            if let advice = check.advice { print("      \(advice)") }
        }
        if found.contains(where: { !$0.passed }) { exit(1) }
    case "inspect":
        let saved = try arguments.dropFirst().first.map { try loadCapture(from: URL(fileURLWithPath: $0)) }
        let phone: Phone = saved.map { RecordedPhone(captures: [$0]) } ?? MirroringPhone()
        let seen = try labels(in: try await phone.capture())
        for label in seen {
            print(String(format: "%.2f %.2f  %@", label.center.x, label.center.y, label.text))
        }
        let page = ProductPage(among: seen)
        if let price = page.afterVoucherPrice { print("After-voucher price: \(inPesos(price))") }
        if let saving = page.specialVoucherSaving {
            print("Special voucher saving: \(inPesos(saving))" + (page.timeLeft.map { ", ends in \($0)" } ?? ""))
        }
    case "redact":
        guard arguments.count >= 5, (arguments.count - 3) % 2 == 0 else {
            print(usage)
            exit(2)
        }
        let capture = URL(fileURLWithPath: arguments[1])
        let saved = URL(fileURLWithPath: arguments[2])
        guard capture.standardizedFileURL != saved.standardizedFileURL else {
            FileHandle.standardError.write(Data("Save to a new file, so the capture itself is left as it was.\n".utf8))
            exit(2)
        }
        var words: [String] = []
        var areas: [CGRect] = []
        for at in stride(from: 3, to: arguments.count, by: 2) {
            let value = arguments[at + 1]
            let numbers = value.split(separator: ",").compactMap { Double($0) }
            switch arguments[at] {
            case "--words":
                words.append(value)
            case "--area" where numbers.count == 4:
                areas.append(CGRect(x: numbers[0], y: numbers[1], width: numbers[2], height: numbers[3]))
            default:
                print(usage)
                exit(2)
            }
        }
        try save(try redact(try loadCapture(from: capture), words: words, areas: areas), to: saved)
        print("Saved \(saved.path)")
    case "run":
        guard arguments.count == 2 else {
            print(usage)
            exit(2)
        }
        let config = try Config(file: URL(fileURLWithPath: arguments[1]))
        // A path may start with a tilde for the home folder, as it would in the terminal.
        let file = URL(fileURLWithPath: (config.runLog as NSString).expandingTildeInPath)
        // Every line goes to the terminal and to the run log. A later line that cannot be written is let go,
        // so that a full disk does not end a run that is watching.
        let say: (String) -> Void = {
            print("\(Date().formatted(date: .omitted, time: .standard))  \($0)")
            try? log($0, to: file, at: Date())
        }
        let alarm = try macAlarm(
            sound: config.alarmSound.map { URL(fileURLWithPath: ($0 as NSString).expandingTildeInPath) }, say: say)
        // A run log that cannot be written is found here, before the run, and not after a night of watching.
        try log("The run started, watching \(config.watchList.map(\.item).joined(separator: ", ")).", to: file, at: Date())
        // A sleeping Mac ends the mirroring, so it is kept awake for as long as the run lasts.
        let awake = ProcessInfo.processInfo.beginActivity(
            options: [.idleSystemSleepDisabled, .idleDisplaySleepDisabled], reason: "A run is watching the phone")
        defer { ProcessInfo.processInfo.endActivity(awake) }
        // Control and C is a stop like any other, so it gets its line in the run log before the run ends.
        signal(SIGINT, SIG_IGN)
        let stoppedByTheUser = DispatchSource.makeSignalSource(signal: SIGINT, queue: .global())
        stoppedByTheUser.setEventHandler {
            say("The run stopped. The user stopped it.")
            exit(130)
        }
        stoppedByTheUser.resume()
        print("Watching \(config.watchList.map(\.item).joined(separator: ", ")). Press Control and C to stop.")
        do {
            let stop = try await run(config, on: MirroringPhone(), time: .real, alarm: alarm, say: say)
            say("The run stopped. \(stop.reason)")
            notify("The run stopped. \(stop.reason)")
        } catch {
            // A run that ends on an error is a stop too, and the user may not be looking at the terminal.
            try? log("The run stopped. \(error.localizedDescription)", to: file, at: Date())
            notify("The run stopped. \(error.localizedDescription)")
            throw error
        }
    case "scroll":
        guard arguments.count == 2, let screens = Double(arguments[1]) else {
            print(usage)
            exit(2)
        }
        try await MirroringPhone().scroll(by: screens)
        print("Sent a scroll of \(screens) screens. Take a capture to see where it ended.")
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
