import 'package:json_annotation/json_annotation.dart';

part 'link_data.g.dart';

@JsonSerializable()
class LinkData {
  final String url;

  LinkData({
    required this.url,
  });

  factory LinkData.fromJson(Map<String, dynamic> json) =>
      _$LinkDataFromJson(json);

  Map<String, dynamic> toJson() => _$LinkDataToJson(this);
}
