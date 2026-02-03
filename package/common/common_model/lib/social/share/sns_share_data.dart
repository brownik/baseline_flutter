import 'package:json_annotation/json_annotation.dart';

part 'sns_share_data.g.dart';

@JsonSerializable()
class SnsShareData {
  final String socialType;
  final Map<String, dynamic> data;

  SnsShareData({required this.socialType, required this.data});

  factory SnsShareData.fromJson(Map<String, dynamic> json) =>
      _$SnsShareDataFromJson(json);

  Map<String, dynamic> toJson() => _$SnsShareDataToJson(this);
}
