import Foundation

struct KakaoShareTemplateLinkData: Codable {
    var webUrl: String? = nil
    var mobileUrl: String? = nil
    var androidExecutionParams: [String: String]? = nil
    var iosExecutionParams: [String: String]? = nil
}
