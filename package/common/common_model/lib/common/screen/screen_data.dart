import 'package:json_annotation/json_annotation.dart';

part 'screen_data.g.dart';

@JsonSerializable()
class ScreenData {
  final dynamic data;
  final String? error;

  ScreenData({
    this.data,
    this.error,
  });

  factory ScreenData.fromJson(Map<String, dynamic> json) =>
      _$ScreenDataFromJson(json);

  Map<String, dynamic> toJson() => _$ScreenDataToJson(this);
}
