import 'package:json_annotation/json_annotation.dart';

part 'inside_network_data.g.dart';

@JsonSerializable()
class InsideNetworkData {
  final String ip, broadcastIp;

  InsideNetworkData({
    required this.ip,
    required this.broadcastIp,
  });

  factory InsideNetworkData.fromJson(Map<String, dynamic> json) =>
      _$InsideNetworkDataFromJson(json);

  Map<String, dynamic> toJson() => _$InsideNetworkDataToJson(this);
}
