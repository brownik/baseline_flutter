import Foundation

struct KakaoShareLocationTemplateData: KakaoShareBaseTemplateData {
    var address: String
    var addressTitle: String
    var content: KakaoShareTemplateContentData? = nil
    var social: KakaoShareTemplateSocialData? = nil
}
