import Foundation

struct KakaoShareTextTemplateData: KakaoShareBaseTemplateData {
    var text: String
    var link: KakaoShareTemplateLinkData? = nil
}
