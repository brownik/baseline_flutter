import 'package:json_annotation/json_annotation.dart';

part 'location_data.g.dart';

@JsonSerializable()
class LocationData {
  final String lat, lng;

  LocationData({required this.lat, required this.lng});

  factory LocationData.fromJson(Map<String, dynamic> json) =>
      _$LocationDataFromJson(json);

  Map<String, dynamic> toJson() => _$LocationDataToJson(this);

  static double _toDouble(dynamic value) {
    try {
      switch (value) {
        case double _:
          return value;
        case int _:
          return value.toDouble();
        case num _:
          return value.toDouble();
        case String _:
          return double.parse(value);
        default:
          return value;
      }
    } catch (e) {
      return 0.0;
    }
  }
}

@JsonSerializable()
class OpenMapData extends LocationData {
  final String socialType;

  OpenMapData({
    required super.lat,
    required super.lng,
    required this.socialType,
  });

  factory OpenMapData.fromJson(Map<String, dynamic> json) =>
      _$OpenMapDataFromJson(json);

  @override
  Map<String, dynamic> toJson() => _$OpenMapDataToJson(this);
}

@JsonSerializable()
class OpenNaviData extends LocationData {
  final String title;

  OpenNaviData({required super.lat, required super.lng, required this.title});

  factory OpenNaviData.fromJson(Map<String, dynamic> json) =>
      _$OpenNaviDataFromJson(json);

  @override
  Map<String, dynamic> toJson() => _$OpenNaviDataToJson(this);
}
