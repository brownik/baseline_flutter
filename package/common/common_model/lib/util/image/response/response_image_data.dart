import 'package:json_annotation/json_annotation.dart';

part 'response_image_data.g.dart';

@JsonSerializable()
class ResponseImageData {
  final String returnType;
  final List<String>? imageList;

  ResponseImageData({required this.returnType, this.imageList,});

  factory ResponseImageData.fromJson(Map<String, dynamic> json) =>
      _$ResponseImageDataFromJson(json);

  Map<String, dynamic> toJson() => _$ResponseImageDataToJson(this);
}
