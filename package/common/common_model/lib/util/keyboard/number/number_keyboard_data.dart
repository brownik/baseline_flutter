import 'package:common_model/util/keyboard/number_keyboard_setting.dart';
import 'package:json_annotation/json_annotation.dart';

part 'number_keyboard_data.g.dart';

@JsonSerializable()
class NumberKeyboardData {
  final String text;
  final double size;
  final NumberKeyboardSetting setting;

  NumberKeyboardData({
    required this.text,
    required this.size,
    required this.setting,
  });

  factory NumberKeyboardData.fromJson(Map<String, dynamic> json) =>
      _$NumberKeyboardDataFromJson(json);

  Map<String, dynamic> toJson() => _$NumberKeyboardDataToJson(this);
}
