import 'package:json_annotation/json_annotation.dart';

import '../link/kakao_share_template_link_data.dart';

part 'kakao_share_template_content_data.g.dart';

@JsonSerializable()
class KakaoShareTemplateContentData {
  final String? title, description, imageUrl;
  final KakaoShareTemplateLinkData? link;

  KakaoShareTemplateContentData({
    this.title,
    this.description,
    this.imageUrl,
    this.link,
  });

  factory KakaoShareTemplateContentData.fromJson(Map<String, dynamic> json) =>
      _$KakaoShareTemplateContentDataFromJson(json);

  Map<String, dynamic> toJson() => _$KakaoShareTemplateContentDataToJson(this);
}
