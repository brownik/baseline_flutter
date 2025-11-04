import 'package:json_annotation/json_annotation.dart';

part 'result_permission_data.g.dart';

@JsonSerializable()
class ResultPermissionData {
  final bool granted;
  final List<String>? deniedList;

  ResultPermissionData({
    required this.granted,
    this.deniedList,
  });

  factory ResultPermissionData.fromJson(Map<String, dynamic> json) =>
      _$ResultPermissionDataFromJson(json);

  Map<String, dynamic> toJson() => _$ResultPermissionDataToJson(this);
}
