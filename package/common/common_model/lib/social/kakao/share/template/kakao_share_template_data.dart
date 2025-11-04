import 'package:json_annotation/json_annotation.dart';

part 'kakao_share_template_data.g.dart';

@JsonSerializable()
class KakaoShareTemplateData {
  final String templateType;
  final Map<String, dynamic> templateData;

  KakaoShareTemplateData({required this.templateType, required this.templateData,});

  factory KakaoShareTemplateData.fromJson(Map<String, dynamic> json) =>
      _$KakaoShareTemplateDataFromJson(json);

  Map<String, dynamic> toJson() => _$KakaoShareTemplateDataToJson(this);
}
