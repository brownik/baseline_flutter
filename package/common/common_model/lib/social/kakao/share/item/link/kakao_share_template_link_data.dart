import 'package:json_annotation/json_annotation.dart';

part 'kakao_share_template_link_data.g.dart';

@JsonSerializable()
class KakaoShareTemplateLinkData {
  final String? webUrl, mobileUrl;
  final Map<String, String>? androidExecutionParams, iosExecutionParams;

  KakaoShareTemplateLinkData({
    this.webUrl,
    this.mobileUrl,
    this.androidExecutionParams,
    this.iosExecutionParams,
  });

  factory KakaoShareTemplateLinkData.fromJson(Map<String, dynamic> json) =>
      _$KakaoShareTemplateLinkDataFromJson(json);

  Map<String, dynamic> toJson() => _$KakaoShareTemplateLinkDataToJson(this);
}
