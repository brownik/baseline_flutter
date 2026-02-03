import 'package:json_annotation/json_annotation.dart';

part 'forward_geocoding_data.g.dart';

@JsonSerializable()
class ForwardGeocodingData {
  final String status;
  final List<ForwardGeocodingDetailData> addresses;

  ForwardGeocodingData({
    required this.status,
    required this.addresses,
  });

  factory ForwardGeocodingData.fromJson(Map<String, dynamic> json) =>
      _$ForwardGeocodingDataFromJson(json);

  Map<String, dynamic> toJson() => _$ForwardGeocodingDataToJson(this);
}

@JsonSerializable()
class ForwardGeocodingDetailData {
  final String roadAddress, jibunAddress, englishAddress;
  @JsonKey(name: 'x')
  final String longitude;
  @JsonKey(name: 'y')
  final String latitude;

  ForwardGeocodingDetailData({
    required this.roadAddress,
    required this.jibunAddress,
    required this.englishAddress,
    required this.longitude,
    required this.latitude,
  });

  factory ForwardGeocodingDetailData.fromJson(Map<String, dynamic> json) =>
      _$ForwardGeocodingDetailDataFromJson(json);

  Map<String, dynamic> toJson() => _$ForwardGeocodingDetailDataToJson(this);
}
