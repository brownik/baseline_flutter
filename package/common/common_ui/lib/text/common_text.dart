import 'package:flutter/material.dart';

class CommonText extends Text {
  const CommonText(
    super.data, {
    super.key,
    super.style,
    super.textAlign,
    this.backgroundColor,
    this.color,
    this.fontSize,
    this.fontWeight,
    this.fontStyle,
  });

  final Color? backgroundColor;
  final Color? color;
  final double? fontSize;
  final FontWeight? fontWeight;
  final FontStyle? fontStyle;

  @override
  Widget build(BuildContext context) => Text(
        data ?? '',
        key: key,
        style: style ??
            TextStyle(
              decoration: TextDecoration.none,
              backgroundColor: backgroundColor ?? Colors.transparent,
              color: color ?? Colors.black,
              fontSize: fontSize ?? 16,
              fontWeight: fontWeight ?? FontWeight.normal,
              fontStyle: fontStyle ?? FontStyle.normal,
            ),
        textAlign: textAlign ?? TextAlign.center,
      );
}
