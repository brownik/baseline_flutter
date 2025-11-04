import 'package:flutter/material.dart';
import 'common_border.dart';

InputDecoration commonInputDecoration({
  bool? enabled,
  String? labelText,
  InputBorder? focusedBorder,
  InputBorder? enabledBorder,
  InputBorder? border,
  String? counterText,
}) =>
    InputDecoration(
        enabled: enabled ?? true,
        labelText: labelText,
        focusedBorder: focusedBorder ?? commonFocusedBolder(),
        enabledBorder: enabledBorder ?? commonEnabledBolder(),
        border: border ?? commonBorder(),
        counterText: counterText ?? '');
