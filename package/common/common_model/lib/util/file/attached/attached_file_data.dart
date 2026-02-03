import 'package:json_annotation/json_annotation.dart';

part 'attached_file_data.g.dart';

@JsonSerializable()
class AttachedFileData {
  final String? url, uuid;
  final int fileState;

  AttachedFileData({
    this.url,
    this.uuid,
    this.fileState = 0,
  });

  factory AttachedFileData.fromJson(Map<String, dynamic> json) =>
      _$AttachedFileDataFromJson(json);

  Map<String, dynamic> toJson() => _$AttachedFileDataToJson(this);
}

enum FileState {
  NETWORK(0),
  ADDED(1),
  DELETED(2);

  const FileState(
    this.code,
  );

  final int code;

  static FileState getType(String type) => FileState.values.firstWhere(
        (e) => e.name == type,
      );
}
