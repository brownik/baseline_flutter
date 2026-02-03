import 'package:json_annotation/json_annotation.dart';

part 'image_viewer_data.g.dart';

@JsonSerializable()
class ImageViewerData {
  final List<String> uuids;
  final String url;
  final int index;

  ImageViewerData({
    required this.uuids,
    required this.url,
    this.index = 0,
  });

  factory ImageViewerData.fromJson(Map<String, dynamic> json) =>
      _$ImageViewerDataFromJson(json);

  Map<String, dynamic> toJson() => _$ImageViewerDataToJson(this);
}
