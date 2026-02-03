import Foundation

struct SignInData: Codable {
    var type: String
    var id: String? = ""
    var accessToken: String
    var name: String? = ""
    var email: String? = ""
}
