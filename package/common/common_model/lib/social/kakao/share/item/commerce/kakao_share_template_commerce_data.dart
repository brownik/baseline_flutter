import 'package:json_annotation/json_annotation.dart';

part 'kakao_share_template_commerce_data.g.dart';

@JsonSerializable()
class KakaoShareTemplateCommerceData {
  final int regularPrice;
  final int? discountPrice,
      discountRate,
      currencyUnitPosition,
      fixedDiscountPrice;
  final String? productName, currencyUnit;

  KakaoShareTemplateCommerceData({
    required this.regularPrice,
    this.discountPrice,
    this.discountRate,
    this.productName,
    this.currencyUnit,
    this.currencyUnitPosition,
    this.fixedDiscountPrice,
  });

  factory KakaoShareTemplateCommerceData.fromJson(Map<String, dynamic> json) =>
      _$KakaoShareTemplateCommerceDataFromJson(json);

  Map<String, dynamic> toJson() => _$KakaoShareTemplateCommerceDataToJson(this);
}
