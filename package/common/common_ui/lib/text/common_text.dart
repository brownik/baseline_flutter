import 'package:common_util/extension/string_extension.dart';
import 'package:material_ui/material_ui.dart';

class CommonText extends Text {
  const CommonText(
    super.data, {
    super.key,
    super.style,
    super.textAlign,
    super.maxLines,
    this.backgroundColor,
    this.color,
    this.fontSize,
    this.fontWeight,
    this.fontStyle,
    this.hint,
    this.hintColor,
  });

  final Color? backgroundColor;
  final Color? color;
  final Color? hintColor;
  final double? fontSize;
  final FontWeight? fontWeight;
  final FontStyle? fontStyle;
  final String? hint;

  @override
  Widget build(BuildContext context) => Text(
    data.isNotNullOrEmpty ? data! : (hint.isNotNullOrEmpty ? hint! : ''),
    key: key,
    style:
        style ??
        TextStyle(
          decoration: TextDecoration.none,
          backgroundColor: backgroundColor ?? Colors.transparent,
          color: data.isNotNullOrEmpty
              ? color ?? Colors.black
              : hintColor ?? Colors.grey,
          fontSize: fontSize ?? 16,
          fontWeight: fontWeight ?? FontWeight.normal,
          fontStyle: fontStyle ?? FontStyle.normal,
        ),
    textAlign: textAlign ?? TextAlign.center,
    maxLines: maxLines,
  );
}
