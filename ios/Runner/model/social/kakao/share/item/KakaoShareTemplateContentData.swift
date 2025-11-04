import Foundation

struct KakaoShareTemplateContentData: Codable {
    var title: String? = nil
    var description: String? = nil
    var imageUrl: String? = nil
    var link: KakaoShareTemplateLinkData? = nil
}
