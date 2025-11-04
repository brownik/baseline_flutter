import Foundation

struct KakaoShareTemplateButtonData: Codable {
    var title: String
    var link: KakaoShareTemplateLinkData? = nil
}
