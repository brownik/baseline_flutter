import 'package:json_annotation/json_annotation.dart';

import '../../item/link/kakao_share_template_link_data.dart';

part 'kakao_share_text_template_data.g.dart';

@JsonSerializable()
class KakaoShareTextTemplateData {
  final String text;
  final KakaoShareTemplateLinkData? link;

  KakaoShareTextTemplateData({required this.text, this.link,});

  factory KakaoShareTextTemplateData.fromJson(Map<String, dynamic> json) =>
      _$KakaoShareTextTemplateDataFromJson(json);

  Map<String, dynamic> toJson() => _$KakaoShareTextTemplateDataToJson(this);
}
