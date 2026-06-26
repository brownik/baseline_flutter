// 웹→네이티브 파일 다운로드 요청 모델. Set/List 동등성 비교를 위해 Equatable 적용.
import 'package:equatable/equatable.dart';
import 'package:json_annotation/json_annotation.dart';

part 'download_request_data.g.dart';

@JsonSerializable()
class DownloadRequestData extends Equatable {
  final String downloadPath, fileName;
  final String? fileUrl;

  const DownloadRequestData({
    required this.downloadPath,
    required this.fileName,
    this.fileUrl,
  });

  DownloadRequestData downloadRequestData(String url) => DownloadRequestData(
        downloadPath: downloadPath,
        fileUrl: '$url$downloadPath',
        fileName: fileName,
      );

  factory DownloadRequestData.fromJson(Map<String, dynamic> json) =>
      _$DownloadRequestDataFromJson(json);

  Map<String, dynamic> toJson() => _$DownloadRequestDataToJson(this);

  @override
  List<Object?> get props => [downloadPath, fileName, fileUrl];
}
