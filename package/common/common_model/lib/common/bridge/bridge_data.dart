import 'package:json_annotation/json_annotation.dart';

part 'bridge_data.g.dart';

@JsonSerializable()
class BridgeData {
  final String key;
  final dynamic data;

  BridgeData({
    required this.key,
    this.data,
  });

  factory BridgeData.fromJson(Map<String, dynamic> json) =>
      _$BridgeDataFromJson(json);

  Map<String, dynamic> toJson() => _$BridgeDataToJson(this);
}
