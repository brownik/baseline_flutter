import Foundation

struct KakaoShareFeedTemplateData: KakaoShareBaseTemplateData {
    var content: KakaoShareTemplateContentData? = nil
    var itemContent: KakaoShareTemplateItemContentData? = nil
    var social: KakaoShareTemplateSocialData? = nil
    var buttons: [KakaoShareTemplateButtonData]? = nil
}
