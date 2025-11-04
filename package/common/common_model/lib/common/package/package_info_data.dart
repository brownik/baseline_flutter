import 'package:json_annotation/json_annotation.dart';

part 'package_info_data.g.dart';

@JsonSerializable()
class PackageInfoData {
  final String packageName, versionName, versionCode;

  PackageInfoData({
    required this.packageName,
    required this.versionName,
    required this.versionCode,
  });

  factory PackageInfoData.fromJson(Map<String, dynamic> json) =>
      _$PackageInfoDataFromJson(json);

  Map<String, dynamic> toJson() => _$PackageInfoDataToJson(this);
}
