import 'package:json_annotation/json_annotation.dart';

part 'app_link_data.g.dart';

@JsonSerializable()
class AppLinkData {
  final String type, data;

  AppLinkData({
    required this.type,
    required this.data,
  });

  factory AppLinkData.fromJson(Map<String, dynamic> json) =>
      _$AppLinkDataFromJson(json);

  Map<String, dynamic> toJson() => _$AppLinkDataToJson(this);
}
