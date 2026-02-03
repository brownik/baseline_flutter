import Foundation

struct ServerListData: Codable {
    var baseServer: String = ""
    var devServer: [String: String]
}
