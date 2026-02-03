import Foundation

struct SnsShareData: Codable {
    var socialType: String
    var data: AnyCodable
}
