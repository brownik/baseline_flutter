import 'package:material_ui/material_ui.dart';
import 'common_border.dart';

InputDecoration commonInputDecoration({
  bool? enabled,
  Color? fillColor,
  String? labelText,
  InputBorder? focusedBorder,
  InputBorder? enabledBorder,
  InputBorder? border,
  String? counterText,
  String? hintText,
  TextStyle? hintStyle,
  EdgeInsetsGeometry? contentPadding,
}) => InputDecoration(
  enabled: enabled ?? true,
  filled: true,
  fillColor: fillColor ?? Colors.transparent,
  labelText: labelText,
  hintText: hintText,
  hintStyle: hintStyle ?? TextStyle(color: Colors.grey),
  focusedBorder: focusedBorder ?? commonFocusedBolder(),
  enabledBorder: enabledBorder ?? commonEnabledBolder(),
  isDense: true,
  border: border ?? commonBorder(),
  counterText: counterText ?? '',
  contentPadding: contentPadding,
);

BoxDecoration commonBoxDecoration({
  double? radius,
  Color? backgroundColor,
  Color? borderColor,
}) => BoxDecoration(
  color: backgroundColor ?? Colors.white,
  borderRadius: BorderRadius.circular(radius ?? 10),
  border: Border.all(color: borderColor ?? Colors.grey, width: 2),
);
