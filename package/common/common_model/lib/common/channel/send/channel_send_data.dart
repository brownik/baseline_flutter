import 'package:json_annotation/json_annotation.dart';

part 'channel_send_data.g.dart';

@JsonSerializable()
class ChannelSendData {
  final String key;
  final Map<String, dynamic>? data;

  ChannelSendData({
    required this.key,
    this.data,
  });

  factory ChannelSendData.fromJson(Map<String, dynamic> json) =>
      _$ChannelSendDataFromJson(json);

  Map<String, dynamic> toJson() => _$ChannelSendDataToJson(this);
}
