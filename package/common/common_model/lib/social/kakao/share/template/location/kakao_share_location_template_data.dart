import 'package:json_annotation/json_annotation.dart';

import '../../item/content/kakao_share_template_content_data.dart';
import '../../item/social/kakao_share_template_social_data.dart';

part 'kakao_share_location_template_data.g.dart';

@JsonSerializable()
class KakaoShareLocationTemplateData {
  final String address;
  final KakaoShareTemplateContentData? content;
  final KakaoShareTemplateSocialData? social;

  KakaoShareLocationTemplateData({
    required this.address,
    this.content,
    this.social,
  });

  factory KakaoShareLocationTemplateData.fromJson(Map<String, dynamic> json) =>
      _$KakaoShareLocationTemplateDataFromJson(json);

  Map<String, dynamic> toJson() => _$KakaoShareLocationTemplateDataToJson(this);
}
