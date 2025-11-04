import 'package:json_annotation/json_annotation.dart';

part 'sign_in_data.g.dart';

@JsonSerializable()
class SignInData {
  final String type;
  final String? id, email, name, token, accessToken;

  SignInData({
    required this.type,
    this.accessToken,
    this.id,
    this.email,
    this.name,
    this.token,
  });

  factory SignInData.fromJson(Map<String, dynamic> json) =>
      _$SignInDataFromJson(json);

  Map<String, dynamic> toJson() => _$SignInDataToJson(this);
}
