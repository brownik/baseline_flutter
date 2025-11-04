import 'package:json_annotation/json_annotation.dart';

import '../../item/button/kakao_share_template_button_data.dart';
import '../../item/content/kakao_share_template_content_data.dart';
import '../../item/link/kakao_share_template_link_data.dart';

part 'kakao_share_list_template_data.g.dart';

@JsonSerializable()
class KakaoShareListTemplateData {
  final String headerTitle;
  final KakaoShareTemplateLinkData? headerLink;
  final List<KakaoShareTemplateContentData> contents;
  final List<KakaoShareTemplateButtonData>? buttons;

  KakaoShareListTemplateData({
    required this.headerTitle,
    this.headerLink,
    required this.contents,
    this.buttons,
  });

  factory KakaoShareListTemplateData.fromJson(Map<String, dynamic> json) =>
      _$KakaoShareListTemplateDataFromJson(json);

  Map<String, dynamic> toJson() => _$KakaoShareListTemplateDataToJson(this);
}
