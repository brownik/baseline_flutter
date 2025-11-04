import Foundation

struct PreferencesData: Codable {
    let key: String
    var value: AnyCodable? = nil
    var defaultValue: AnyCodable? = nil
}
