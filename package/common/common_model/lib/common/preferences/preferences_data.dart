import 'package:json_annotation/json_annotation.dart';

part 'preferences_data.g.dart';

@JsonSerializable()
class PreferencesData {
  final String key;
  final dynamic value, defaultValue;

  PreferencesData({
    required this.key,
    this.value,
    this.defaultValue,
  });

  factory PreferencesData.fromJson(Map<String, dynamic> json) =>
      _$PreferencesDataFromJson(json);

  Map<String, dynamic> toJson() => _$PreferencesDataToJson(this);
}
