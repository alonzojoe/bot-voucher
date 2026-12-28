import Foundation

public enum ConfigError: LocalizedError, Equatable {
    case missing(String)

    public var errorDescription: String? {
        switch self {
        case .missing(let what): "The config has no \(what)."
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
        targetItem = try Self.named("target item", try values.decodeIfPresent(String.self, forKey: .targetItem))
        targetVoucher = try Self.named(
            "target voucher", try values.decodeIfPresent(String.self, forKey: .targetVoucher))
        secondsBetweenPasses = try values.decodeIfPresent(Double.self, forKey: .secondsBetweenPasses) ?? 30
        timeLimitMinutes = try values.decodeIfPresent(Double.self, forKey: .timeLimitMinutes) ?? 120
    }

    private static func named(_ what: String, _ text: String?) throws -> String {
        let text = (text ?? "").trimmingCharacters(in: .whitespacesAndNewlines)
        guard !text.isEmpty else { throw ConfigError.missing(what) }
        return text
    }

    private enum CodingKeys: String, CodingKey {
        case targetItem, targetVoucher, secondsBetweenPasses, timeLimitMinutes
    }
}
