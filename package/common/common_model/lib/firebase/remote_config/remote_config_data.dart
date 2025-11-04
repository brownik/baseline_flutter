import 'package:json_annotation/json_annotation.dart';

part 'remote_config_data.g.dart';

@JsonSerializable()
class RemoteConfigData {
  final String key;

  RemoteConfigData({
    required this.key,
  });

  factory RemoteConfigData.fromJson(Map<String, dynamic> json) =>
      _$RemoteConfigDataFromJson(json);

  Map<String, dynamic> toJson() => _$RemoteConfigDataToJson(this);
}
