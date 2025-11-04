import 'package:json_annotation/json_annotation.dart';

part 'download_progress_data.g.dart';

@JsonSerializable()
class DownloadProgressData {
  final bool isComplete;
  final int? progress;

  DownloadProgressData({required this.isComplete, this.progress,});

  factory DownloadProgressData.fromJson(Map<String, dynamic> json) =>
      _$DownloadProgressDataFromJson(json);

  Map<String, dynamic> toJson() => _$DownloadProgressDataToJson(this);
}
