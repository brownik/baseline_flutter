import 'package:json_annotation/json_annotation.dart';

part 'network_data.g.dart';

@JsonSerializable()
class NetworkData {
  final bool isWifi;
  final String? address;

  NetworkData({
    required this.isWifi,
    this.address,
  });

  factory NetworkData.fromJson(Map<String, dynamic> json) =>
      _$NetworkDataFromJson(json);

  Map<String, dynamic> toJson() => _$NetworkDataToJson(this);
}
