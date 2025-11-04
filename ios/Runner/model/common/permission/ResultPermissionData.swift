import Foundation

struct ResultPermissionData: Codable {
    let granted: Bool
    var deniedList: [String] = []
}
