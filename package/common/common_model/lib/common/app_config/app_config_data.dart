import 'package:json_annotation/json_annotation.dart';

part 'app_config_data.g.dart';

@JsonSerializable()
class AppConfigData {
  final String version, os, token;

  AppConfigData({
    required this.version,
    required this.os,
    required this.token,
  });

  factory AppConfigData.fromJson(Map<String, dynamic> json) =>
      _$AppConfigDataFromJson(json);

  Map<String, dynamic> toJson() => _$AppConfigDataToJson(this);
}
