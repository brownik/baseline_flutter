import 'package:common_model/common/web/sub_web_purpose_data.dart';
import 'package:json_annotation/json_annotation.dart';

part 'sub_web_data.g.dart';

@JsonSerializable()
class SubWebData {
  final int windowId;
  final SubWebPurposeData subWebPurposeData;
  final dynamic data;

  SubWebData({
    required this.windowId,
    required this.subWebPurposeData,
    this.data,
  });

  factory SubWebData.fromJson(Map<String, dynamic> json) =>
      _$SubWebDataFromJson(json);

  Map<String, dynamic> toJson() => _$SubWebDataToJson(this);
}