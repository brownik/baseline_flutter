import Foundation

struct KakaoShareCommerceTemplateData: KakaoShareBaseTemplateData {
    var content: KakaoShareTemplateContentData? = nil
    var commerce: KakaoShareTemplateCommerceData
    var buttons: [KakaoShareTemplateButtonData]? = nil
}
