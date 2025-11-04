import 'package:json_annotation/json_annotation.dart';

part 'request_permission_data.g.dart';

@JsonSerializable()
class RequestPermissionData {
  final List<String> permissionNames;

  RequestPermissionData({
    required this.permissionNames,
  });

  factory RequestPermissionData.fromJson(Map<String, dynamic> json) =>
      _$RequestPermissionDataFromJson(json);

  Map<String, dynamic> toJson() => _$RequestPermissionDataToJson(this);
}
