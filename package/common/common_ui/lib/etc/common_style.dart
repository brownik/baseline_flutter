import 'package:common_resource/colors/default_colors.dart';
import 'package:flutter/material.dart';

ButtonStyle onButtonStyle({
  double? radius,
  double? height,
  double? width,
}) =>
    TextButton.styleFrom(
      alignment: Alignment.center,
      backgroundColor: DefaultColors.buttonOn.color,
      shadowColor: Colors.transparent,
      surfaceTintColor: Colors.transparent,
      overlayColor: Colors.transparent,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(radius ?? 8),
      ),
      minimumSize: Size(width ?? 0, height ?? 0),
      elevation: 0,
    );

ButtonStyle offButtonStyle({
  double? radius,
  double? height,
  double? width,
}) =>
    TextButton.styleFrom(
      alignment: Alignment.center,
      backgroundColor: DefaultColors.buttonOff.color,
      shadowColor: Colors.transparent,
      surfaceTintColor: Colors.transparent,
      overlayColor: Colors.transparent,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(radius ?? 8),
      ),
      minimumSize: Size(width ?? 0, height ?? 0),
      elevation: 0,
    );

ButtonStyle commonTextButtonStyle({
  Color? textColor,
  Color? backgroundColor,
  Color? sideColor,
  double? sideWidth,
  double? radius,
  double? height,
  double? width,
}) =>
    TextButton.styleFrom(
      foregroundColor: textColor ?? Colors.black,
      alignment: Alignment.center,
      backgroundColor: backgroundColor ?? Colors.transparent,
      shadowColor: Colors.transparent,
      surfaceTintColor: Colors.transparent,
      overlayColor: Colors.transparent,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(radius ?? 8),
        side: BorderSide(
          color: sideColor ?? Colors.transparent,
          width: sideWidth ?? 1,
        ),
      ),
      minimumSize: Size(width ?? 0, height ?? 0),
      elevation: 0,
    );

TextStyle get onTextStyle => TextStyle(
      color: DefaultColors.textOn.color,
      backgroundColor: Colors.transparent,
    );

TextStyle get offTextStyle => TextStyle(
      color: DefaultColors.textOff.color,
      backgroundColor: Colors.transparent,
    );

TextStyle commonTextStyle({
  Color? color,
  Color? backgroundColor,
  double? fontSize,
  FontStyle? fontStyle,
}) =>
    TextStyle(
      color: color ?? Colors.black,
      backgroundColor: backgroundColor ?? Colors.transparent,
      fontSize: fontSize,
      fontStyle: fontStyle,
    );
