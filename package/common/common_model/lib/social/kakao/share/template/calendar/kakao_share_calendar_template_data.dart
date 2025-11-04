import 'package:json_annotation/json_annotation.dart';

import '../../item/button/kakao_share_template_button_data.dart';
import '../../item/content/kakao_share_template_content_data.dart';

part 'kakao_share_calendar_template_data.g.dart';

@JsonSerializable()
class KakaoShareCalendarTemplateData {
  final String idType, id;
  final KakaoShareTemplateContentData? content;
  final List<KakaoShareTemplateButtonData>? buttons;

  KakaoShareCalendarTemplateData({
    required this.idType,
    required this.id,
    this.content,
    this.buttons,
  });

  factory KakaoShareCalendarTemplateData.fromJson(Map<String, dynamic> json) =>
      _$KakaoShareCalendarTemplateDataFromJson(json);

  Map<String, dynamic> toJson() => _$KakaoShareCalendarTemplateDataToJson(this);
}
