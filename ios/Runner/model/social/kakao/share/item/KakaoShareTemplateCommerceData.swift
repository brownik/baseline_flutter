import Foundation

struct KakaoShareTemplateCommerceData: Codable {
    var regularPrice: Int
    var discountPrice: Int? = nil
    var discountRate: Int? = nil
    var productName: String? = nil
    var currencyUnit: String? = nil
    var currencyUnitPosition: Int? = nil
    var fixedDiscountPrice: Int? = nil
}
