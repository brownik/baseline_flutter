import Foundation

struct KakaoShareTemplateItemContentData: Codable {
    var profileText: String? = nil
    var profileImageUrl: String? = nil
    var titleImageUrl: String? = nil
    var titleImageText: String? = nil
    var titleImageCategory: String? = nil
    var itemList: [KakaoShareTemplateItemInfoData]? = nil
    var sum: String? = nil
    var sumOp: String? = nil
}
