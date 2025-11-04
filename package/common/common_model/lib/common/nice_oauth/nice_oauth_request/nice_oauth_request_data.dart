import 'package:json_annotation/json_annotation.dart';

part 'nice_oauth_request_data.g.dart';

@JsonSerializable()
class NiceOauthRequestData {
  final String m;
  @JsonKey(name: 'token_version_id')
  final String tokenVersionId;
  @JsonKey(name: 'enc_data')
  final String encryptionData;
  @JsonKey(name: 'integrity_value')
  final String integrityValue;

  NiceOauthRequestData({
    required this.m,
    required this.tokenVersionId,
    required this.encryptionData,
    required this.integrityValue,
  });

  factory NiceOauthRequestData.fromJson(Map<String, dynamic> json) =>
      _$NiceOauthRequestDataFromJson(json);

  Map<String, dynamic> toJson() => _$NiceOauthRequestDataToJson(this);
}
