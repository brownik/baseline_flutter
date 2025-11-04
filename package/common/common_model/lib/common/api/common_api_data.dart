import 'package:json_annotation/json_annotation.dart';

part 'common_api_data.g.dart';

@JsonSerializable()
class CommonApiData {
  final int type;
  final dynamic result;
  final String? message;
  final String time;

  CommonApiData({
    required this.type,
    this.result,
    this.message,
    required this.time,
  });

  factory CommonApiData.fromJson(Map<String, dynamic> json) =>
      _$CommonApiDataFromJson(json);

  Map<String, dynamic> toJson() => _$CommonApiDataToJson(this);
}
