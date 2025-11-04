import Foundation

struct KakaoShareCalendarTemplateData: KakaoShareBaseTemplateData {
    var idType: String
    var id: String
    var content: KakaoShareTemplateContentData? = nil
    var buttons: [KakaoShareTemplateButtonData]? = nil
}
