import Foundation

public enum ConfigError: LocalizedError, Equatable {
    case missing(String)
    case notAboveZero(String)
    case emptyRange
    case lowestAboveHighest(lowest: Int, highest: Int)
    case shopVoucherNotReadable
    case notATimeOfDay(String)

    public var errorDescription: String? {
        switch self {
        case .missing(let what): "The config has no \(what)."
        case .notAboveZero(let what): "The \(what) in the config must be above zero."
        case .emptyRange: "A range in the config has no lowest and no highest amount. Give at least one."
        case .lowestAboveHighest(let lowest, let highest):
            "A range in the config has its lowest amount, \(lowest), above its highest, \(highest)."
        case .notATimeOfDay(let text):
            "The start time \(text) in the config is not a time of day. Write it in 24 hour form with two digits for each part, such as 23:59 or 07:05:30."
        case .shopVoucherNotReadable:
            "The bot cannot read shop vouchers yet, so it cannot watch for a shop voucher saving. Take that range out of the config."
        }
    }
}

/// A lowest and a highest amount of pesos. Either end can be left out, which leaves that end open.
public struct PesoRange: Decodable, Equatable {
    public let lowest: Int?
    public let highest: Int?

    public init(from decoder: Decoder) throws {
        let values = try decoder.container(keyedBy: CodingKeys.self)
        lowest = try values.decodeIfPresent(Int.self, forKey: .lowest)
        highest = try values.decodeIfPresent(Int.self, forKey: .highest)
        // A range with no ends would hold for any amount, which is never what a typing slip meant.
        guard lowest != nil || highest != nil else { throw ConfigError.emptyRange }
        // Nothing could ever be inside such a range, so the bot would watch in silence for ever.
        if let lowest, let highest, lowest > highest {
            throw ConfigError.lowestAboveHighest(lowest: lowest, highest: highest)
        }
    }

    private enum CodingKeys: String, CodingKey {
        case lowest, highest
    }

    public init(lowest: Int?, highest: Int?) {
        self.lowest = lowest
        self.highest = highest
    }
}

/// One product in the watch list, and the ranges that make it a match.
public struct TargetItem: Decodable, Equatable {
    /// Part of the product's name, as the cart and the product page show it.
    public let item: String
    public let afterVoucherPrice: PesoRange
    public let specialVoucherSaving: PesoRange?

    public init(from decoder: Decoder) throws {
        let values = try decoder.container(keyedBy: CodingKeys.self)
        item = (try values.decodeIfPresent(String.self, forKey: .item) ?? "")
            .trimmingCharacters(in: .whitespacesAndNewlines)
        guard !item.isEmpty else { throw ConfigError.missing("item in the watch list") }
        // Without it the bot would not know which price the user is willing to hear about.
        guard let price = try values.decodeIfPresent(PesoRange.self, forKey: .afterVoucherPrice) else {
            throw ConfigError.missing("after-voucher price range for \(item)")
        }
        afterVoucherPrice = price
        specialVoucherSaving = try values.decodeIfPresent(PesoRange.self, forKey: .specialVoucherSaving)
        // shortcut: no real capture of a shop voucher exists yet, read it and drop this once one does
        guard !values.contains(.shopVoucherSaving) else { throw ConfigError.shopVoucherNotReadable }
    }

    private enum CodingKeys: String, CodingKey {
        case item, afterVoucherPrice, specialVoucherSaving, shopVoucherSaving
    }
}

/// Where the run log is kept unless the config names a file. The connect command has no config and always uses it.
public let defaultRunLog = "bot-voucher.log"

/// What a run watches for, and how patiently.
public struct Config: Decodable, Equatable {
    public let watchList: [TargetItem]
    public let secondsBetweenPasses: Double
    public let timeLimitMinutes: Double
    /// A sound file to ring instead of the bot's own alarm.
    public let alarmSound: String?
    /// The file the run log is kept in.
    public let runLog: String
    /// The time of day a run waits for before it starts watching. Without one it starts at once.
    public let startTime: TimeOfDay?

    public init(json: String) throws {
        self = try JSONDecoder().decode(Config.self, from: Data(json.utf8))
    }

    public init(file: URL) throws {
        try self.init(json: try String(contentsOf: file, encoding: .utf8))
    }

    public init(from decoder: Decoder) throws {
        let values = try decoder.container(keyedBy: CodingKeys.self)
        watchList = try values.decodeIfPresent([TargetItem].self, forKey: .watchList) ?? []
        guard !watchList.isEmpty else { throw ConfigError.missing("watch list") }
        secondsBetweenPasses = try values.decodeIfPresent(Double.self, forKey: .secondsBetweenPasses) ?? 60
        timeLimitMinutes = try values.decodeIfPresent(Double.self, forKey: .timeLimitMinutes) ?? 120
        alarmSound = try values.decodeIfPresent(String.self, forKey: .alarmSound)
        runLog = try values.decodeIfPresent(String.self, forKey: .runLog) ?? defaultRunLog
        // A start time that cannot be read is refused here. Read as none, the run would start at once
        // and be over before the time the user meant.
        startTime = try values.decodeIfPresent(String.self, forKey: .startTime).map { text in
            guard let time = TimeOfDay(text) else { throw ConfigError.notATimeOfDay(text) }
            return time
        }
        // A pace of zero would open product pages over and over without a pause.
        guard secondsBetweenPasses > 0 else { throw ConfigError.notAboveZero("seconds between passes") }
        guard timeLimitMinutes > 0 else { throw ConfigError.notAboveZero("time limit") }
    }

    private enum CodingKeys: String, CodingKey {
        case watchList, secondsBetweenPasses, timeLimitMinutes, alarmSound, runLog, startTime
    }
}
