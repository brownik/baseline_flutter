import 'package:material_ui/material_ui.dart';

Widget roundContainer(
  Widget widget, {
  AlignmentGeometry alignment = Alignment.center,
  double? marginAll,
  double marginHorizontal = 0,
  double marginVertical = 0,
  double? paddingAll,
  double paddingHorizontal = 0,
  double paddingVertical = 0,
  double? width,
  double? height,
  double? radius,
  Color? backgroundColor,
  Color? borderColor,
}) => Padding(
  padding: marginAll != null
      ? EdgeInsets.all(marginAll)
      : EdgeInsets.symmetric(
          horizontal: marginHorizontal,
          vertical: marginVertical,
        ),
  child: Container(
    height: height,
    width: width,
    decoration: BoxDecoration(
      color: backgroundColor ?? Colors.white,
      borderRadius: BorderRadius.circular(radius ?? 10),
      border: Border.all(color: borderColor ?? Colors.grey, width: 2),
    ),
    child: Padding(
      padding: paddingAll != null
          ? EdgeInsets.all(paddingAll)
          : EdgeInsets.symmetric(
              horizontal: paddingHorizontal,
              vertical: paddingVertical,
            ),
      child: widget,
    ),
  ),
);
