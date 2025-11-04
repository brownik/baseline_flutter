import 'package:json_annotation/json_annotation.dart';

part 'social_type_data.g.dart';

@JsonSerializable()
class SocialTypeData {
  final String type;

  SocialTypeData({
    required this.type,
  });

  factory SocialTypeData.fromJson(Map<String, dynamic> json) =>
      _$SocialTypeDataFromJson(json);

  Map<String, dynamic> toJson() => _$SocialTypeDataToJson(this);
}
