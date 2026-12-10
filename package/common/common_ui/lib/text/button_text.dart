import 'package:common_resource/colors/default_colors.dart';
import 'package:material_ui/material_ui.dart';

class ButtonText extends Text {
  ButtonText(
    super.data, {
    super.key,
    super.style,
    super.textAlign,
    this.onOff = false,
    this.fontSize,
  });

  final bool onOff;
  final double? fontSize;

  @override
  Widget build(BuildContext context) => Text(
    data ?? '',
    key: key,
    style:
        style ??
        TextStyle(
          color: onOff
              ? DefaultColors.textOn.color
              : DefaultColors.textOff.color,
          fontSize: fontSize ?? 16,
        ),
    textAlign: textAlign ?? TextAlign.center,
  );
}
