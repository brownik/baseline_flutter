import 'package:json_annotation/json_annotation.dart';

part 'user_info_data.g.dart';

@JsonSerializable()
class UserInfoData {
  final String? type;
  @JsonKey(name: 'mbrUid')
  final int id;
  final String? email, nickName;

  UserInfoData({
    this.type,
    required this.id,
    this.email,
    this.nickName,
  });

  factory UserInfoData.fromJson(Map<String, dynamic> json) =>
      _$UserInfoDataFromJson(json);

  Map<String, dynamic> toJson() => _$UserInfoDataToJson(this);
}
