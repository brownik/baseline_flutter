import Foundation

struct KakaoShareListTemplateData: KakaoShareBaseTemplateData {
    var headerTitle: String
    var headerLink: KakaoShareTemplateLinkData? = nil
    var contents: [KakaoShareTemplateContentData]
    var buttons: [KakaoShareTemplateButtonData]? = nil
}
