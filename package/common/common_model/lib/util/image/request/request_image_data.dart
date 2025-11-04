import 'package:json_annotation/json_annotation.dart';

part 'request_image_data.g.dart';

@JsonSerializable()
class RequestImageData {
  final String type, returnType;
  final int limit;

  RequestImageData({
    required this.type,
    required this.returnType,
    required this.limit,
  });

  factory RequestImageData.fromJson(Map<String, dynamic> json) =>
      _$RequestImageDataFromJson(json);

  Map<String, dynamic> toJson() => _$RequestImageDataToJson(this);
}
