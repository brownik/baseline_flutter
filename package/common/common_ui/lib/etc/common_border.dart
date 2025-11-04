import 'package:flutter/material.dart';

OutlineInputBorder commonBorder({
  BorderSide? borderSide,
  BorderRadius? borderRadius,
  double? gapPadding,
}) =>
    OutlineInputBorder(
      borderSide: borderSide ??
          BorderSide(
            width: 1,
            color: Colors.grey,
          ),
      borderRadius: borderRadius ?? BorderRadius.all(Radius.circular(10.0)),
      gapPadding: gapPadding ?? 4.0,
    );

OutlineInputBorder commonFocusedBolder({
  BorderSide? borderSide,
  BorderRadius? borderRadius,
  double? gapPadding = 4.0,
}) =>
    OutlineInputBorder(
      borderSide: borderSide ??
          BorderSide(
            width: 1,
            color: Colors.redAccent,
          ),
      borderRadius: borderRadius ?? BorderRadius.all(Radius.circular(10.0)),
      gapPadding: gapPadding ?? 4.0,
    );

OutlineInputBorder commonEnabledBolder({
  BorderSide? borderSide,
  BorderRadius? borderRadius,
  double? gapPadding,
}) =>
    OutlineInputBorder(
      borderSide: borderSide ??
          BorderSide(
            width: 1,
            color: Colors.black,
          ),
      borderRadius: borderRadius ?? BorderRadius.all(Radius.circular(10.0)),
      gapPadding: gapPadding ?? 4.0,
    );
