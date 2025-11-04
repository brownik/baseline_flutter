import 'package:json_annotation/json_annotation.dart';

part 'channel_receive_data.g.dart';

@JsonSerializable()
class ChannelReceiveData {
  final bool success;
  final String? error;
  final Map<String, dynamic>? data;

  ChannelReceiveData({
    required this.success,
    this.error,
    this.data,
  });

  factory ChannelReceiveData.fromJson(Map<String, dynamic> json) =>
      _$ChannelReceiveDataFromJson(json);

  Map<String, dynamic> toJson() => _$ChannelReceiveDataToJson(this);
}
