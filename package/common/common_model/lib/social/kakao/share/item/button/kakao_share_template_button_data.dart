import 'package:json_annotation/json_annotation.dart';

import '../link/kakao_share_template_link_data.dart';

part 'kakao_share_template_button_data.g.dart';

@JsonSerializable()
class KakaoShareTemplateButtonData {
  final String title;
  final KakaoShareTemplateLinkData? link;

  KakaoShareTemplateButtonData({
    required this.title,
    this.link,
  });

  factory KakaoShareTemplateButtonData.fromJson(Map<String, dynamic> json) =>
      _$KakaoShareTemplateButtonDataFromJson(json);

  Map<String, dynamic> toJson() => _$KakaoShareTemplateButtonDataToJson(this);
}
