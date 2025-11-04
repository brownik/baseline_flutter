import 'package:json_annotation/json_annotation.dart';

part 'kakao_share_template_social_data.g.dart';

@JsonSerializable()
class KakaoShareTemplateSocialData {
  final int? likeCount, commentCount, sharedCount;

  KakaoShareTemplateSocialData({
    this.likeCount,
    this.commentCount,
    this.sharedCount,
  });

  factory KakaoShareTemplateSocialData.fromJson(Map<String, dynamic> json) =>
      _$KakaoShareTemplateSocialDataFromJson(json);

  Map<String, dynamic> toJson() => _$KakaoShareTemplateSocialDataToJson(this);
}
