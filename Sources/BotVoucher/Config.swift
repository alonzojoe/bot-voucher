import Foundation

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
        targetItem = try values.decode(String.self, forKey: .targetItem)
        targetVoucher = try values.decode(String.self, forKey: .targetVoucher)
        secondsBetweenPasses = try values.decodeIfPresent(Double.self, forKey: .secondsBetweenPasses) ?? 30
        timeLimitMinutes = try values.decodeIfPresent(Double.self, forKey: .timeLimitMinutes) ?? 120
    }

    private enum CodingKeys: String, CodingKey {
        case targetItem, targetVoucher, secondsBetweenPasses, timeLimitMinutes
    }
}
