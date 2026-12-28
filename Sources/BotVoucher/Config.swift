import Foundation

public enum ConfigError: LocalizedError, Equatable {
    case missing(String)
    case notAboveZero(String)

    public var errorDescription: String? {
        switch self {
        case .missing(let what): "The config has no \(what)."
        case .notAboveZero(let what): "The \(what) in the config must be above zero."
        }
    }
}

/// What a run watches for, and how patiently.
public struct Config: Decodable, Equatable {
    public let targetItem: String
    public let targetVoucher: String
    public let secondsBetweenPasses: Double
    public let timeLimitMinutes: Double

    public init(json: String) throws {
        self = try JSONDecoder().decode(Config.self, from: Data(json.utf8))
    }

    public init(from decoder: Decoder) throws {
        let values = try decoder.container(keyedBy: CodingKeys.self)
        targetItem = try Self.required("target item", try values.decodeIfPresent(String.self, forKey: .targetItem))
        targetVoucher = try Self.required(
            "target voucher", try values.decodeIfPresent(String.self, forKey: .targetVoucher))
        secondsBetweenPasses = try values.decodeIfPresent(Double.self, forKey: .secondsBetweenPasses) ?? 30
        timeLimitMinutes = try values.decodeIfPresent(Double.self, forKey: .timeLimitMinutes) ?? 120
        // A pace of zero would open the target item over and over without a pause.
        guard secondsBetweenPasses > 0 else { throw ConfigError.notAboveZero("seconds between passes") }
        guard timeLimitMinutes > 0 else { throw ConfigError.notAboveZero("time limit") }
    }

    private static func required(_ what: String, _ text: String?) throws -> String {
        let text = (text ?? "").trimmingCharacters(in: .whitespacesAndNewlines)
        guard !text.isEmpty else { throw ConfigError.missing(what) }
        return text
    }

    private enum CodingKeys: String, CodingKey {
        case targetItem, targetVoucher, secondsBetweenPasses, timeLimitMinutes
    }
}
