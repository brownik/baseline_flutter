import 'package:json_annotation/json_annotation.dart';

import '../item_info/kakao_share_template_item_info_data.dart';

part 'kakao_share_template_item_content_data.g.dart';

@JsonSerializable()
class KakaoShareTemplateItemContentData {
  final String? profileText,
      profileImageUrl,
      titleImageUrl,
      titleImageText,
      titleImageCategory,
      sum,
      sumOp;
  final List<KakaoShareTemplateItemInfoData>? itemList;

  KakaoShareTemplateItemContentData({
    this.profileText,
    this.profileImageUrl,
    this.titleImageUrl,
    this.titleImageText,
    this.titleImageCategory,
    this.itemList,
    this.sum,
    this.sumOp,
  });

  factory KakaoShareTemplateItemContentData.fromJson(
          Map<String, dynamic> json) =>
      _$KakaoShareTemplateItemContentDataFromJson(json);

  Map<String, dynamic> toJson() =>
      _$KakaoShareTemplateItemContentDataToJson(this);
}
