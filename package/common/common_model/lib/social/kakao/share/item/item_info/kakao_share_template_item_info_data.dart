import 'package:json_annotation/json_annotation.dart';

part 'kakao_share_template_item_info_data.g.dart';

@JsonSerializable()
class KakaoShareTemplateItemInfoData {
  final String item, itemOp;

  KakaoShareTemplateItemInfoData({
    required this.item,
    required this.itemOp,
  });

  factory KakaoShareTemplateItemInfoData.fromJson(Map<String, dynamic> json) =>
      _$KakaoShareTemplateItemInfoDataFromJson(json);

  Map<String, dynamic> toJson() => _$KakaoShareTemplateItemInfoDataToJson(this);
}
