import 'package:json_annotation/json_annotation.dart';

part 'download_request_data.g.dart';

@JsonSerializable()
class DownloadRequestData {
  final String downloadPath, fileName;
  final String? fileUrl;

  DownloadRequestData({
    required this.downloadPath,
    required this.fileName,
    this.fileUrl,
  });

  DownloadRequestData downloadRequestData(String url) => DownloadRequestData(
        downloadPath: downloadPath,
        fileUrl: '$url${this.downloadPath}',
        fileName: fileName,
      );

  factory DownloadRequestData.fromJson(Map<String, dynamic> json) =>
      _$DownloadRequestDataFromJson(json);

  Map<String, dynamic> toJson() => _$DownloadRequestDataToJson(this);
}
