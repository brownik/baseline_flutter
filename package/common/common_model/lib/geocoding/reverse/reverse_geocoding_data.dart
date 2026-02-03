import 'package:json_annotation/json_annotation.dart';

part 'reverse_geocoding_data.g.dart';

@JsonSerializable()
class GeocodingStatusData {
  final int code;
  final String name;
  final String message;

  GeocodingStatusData({
    required this.code,
    required this.name,
    required this.message,
  });

  factory GeocodingStatusData.fromJson(Map<String, dynamic> json) =>
      _$GeocodingStatusDataFromJson(json);

  Map<String, dynamic> toJson() => _$GeocodingStatusDataToJson(this);
}

@JsonSerializable()
class ReverseGeocodingData {
  final GeocodingStatusData status;
  final List<ReverseGeocodingDetailData> results;

  ReverseGeocodingData({
    required this.status,
    required this.results,
  });

  factory ReverseGeocodingData.fromJson(Map<String, dynamic> json) =>
      _$ReverseGeocodingDataFromJson(json);

  Map<String, dynamic> toJson() => _$ReverseGeocodingDataToJson(this);
}

@JsonSerializable()
class ReverseGeocodingDetailData {
  final String name;
  final ReverseGeocodingLandData? land;
  final ReverseGeocodingRegionData region;

  ReverseGeocodingDetailData({
    required this.name,
    required this.region,
    required this.land,
  });

  factory ReverseGeocodingDetailData.fromJson(Map<String, dynamic> json) =>
      _$ReverseGeocodingDetailDataFromJson(json);

  Map<String, dynamic> toJson() => _$ReverseGeocodingDetailDataToJson(this);

  String getAddress() {
    final parts = <String>[];

    void addIfNotEmpty(String? value) {
      if (value?.isNotEmpty == true) {
        parts.add(value!);
      }
    }

    addIfNotEmpty(region.area1?.name);
    addIfNotEmpty(region.area2?.name);
    addIfNotEmpty(region.area3?.name);
    addIfNotEmpty(region.area4?.name);
    addIfNotEmpty(land?.name);

    final landNumber = _getLandNumber(land);
    addIfNotEmpty(landNumber);

    return parts.join(' ');
  }

  String? _getLandNumber(ReverseGeocodingLandData? land) {
    if (land == null) return null;

    final numbers = <String>[];
    if (land.number1?.isNotEmpty == true) numbers.add(land.number1!);
    if (land.number2?.isNotEmpty == true) numbers.add(land.number2!);

    if (numbers.isEmpty) return null;
    return numbers.join('-');
  }
}

@JsonSerializable()
class ReverseGeocodingRegionData {
  final ReverseGeocodingAreaData? area0, area1, area2, area3, area4;

  ReverseGeocodingRegionData({
    this.area0,
    this.area1,
    this.area2,
    this.area3,
    this.area4,
  });

  factory ReverseGeocodingRegionData.fromJson(Map<String, dynamic> json) =>
      _$ReverseGeocodingRegionDataFromJson(json);

  Map<String, dynamic> toJson() => _$ReverseGeocodingRegionDataToJson(this);
}

@JsonSerializable()
class ReverseGeocodingAreaData {
  final String? name;

  ReverseGeocodingAreaData({
    this.name,
  });

  factory ReverseGeocodingAreaData.fromJson(Map<String, dynamic> json) =>
      _$ReverseGeocodingAreaDataFromJson(json);

  Map<String, dynamic> toJson() => _$ReverseGeocodingAreaDataToJson(this);
}

@JsonSerializable()
class ReverseGeocodingLandData {
  final String? name;
  final String? number1, number2;

  ReverseGeocodingLandData({
    this.name,
    this.number1,
    this.number2,
  });

  factory ReverseGeocodingLandData.fromJson(Map<String, dynamic> json) =>
      _$ReverseGeocodingLandDataFromJson(json);

  Map<String, dynamic> toJson() => _$ReverseGeocodingLandDataToJson(this);
}
