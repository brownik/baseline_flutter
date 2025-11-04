import 'package:json_annotation/json_annotation.dart';

import '../../item/button/kakao_share_template_button_data.dart';
import '../../item/content/kakao_share_template_content_data.dart';
import '../../item/item_content/kakao_share_template_item_content_data.dart';
import '../../item/social/kakao_share_template_social_data.dart';

part 'kakao_share_feed_template_data.g.dart';

@JsonSerializable()
class KakaoShareFeedTemplateData {
  final KakaoShareTemplateContentData? content;
  final KakaoShareTemplateItemContentData? itemContent;
  final KakaoShareTemplateSocialData? social;
  final List<KakaoShareTemplateButtonData>? buttons;

  KakaoShareFeedTemplateData({this.content, this.itemContent, this.social, this.buttons,});

  factory KakaoShareFeedTemplateData.fromJson(Map<String, dynamic> json) =>
      _$KakaoShareFeedTemplateDataFromJson(json);

  Map<String, dynamic> toJson() => _$KakaoShareFeedTemplateDataToJson(this);
}
