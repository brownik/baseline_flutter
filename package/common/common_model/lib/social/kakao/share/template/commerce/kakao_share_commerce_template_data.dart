import 'package:json_annotation/json_annotation.dart';

import '../../item/button/kakao_share_template_button_data.dart';
import '../../item/commerce/kakao_share_template_commerce_data.dart';
import '../../item/content/kakao_share_template_content_data.dart';

part 'kakao_share_commerce_template_data.g.dart';

@JsonSerializable()
class KakaoShareCommerceTemplateData {
  final KakaoShareTemplateContentData? content;
  final KakaoShareTemplateCommerceData commerce;
  final List<KakaoShareTemplateButtonData>? buttons;

  KakaoShareCommerceTemplateData({
    this.content,
    required this.commerce,
    this.buttons,
  });

  factory KakaoShareCommerceTemplateData.fromJson(Map<String, dynamic> json) =>
      _$KakaoShareCommerceTemplateDataFromJson(json);

  Map<String, dynamic> toJson() => _$KakaoShareCommerceTemplateDataToJson(this);
}
