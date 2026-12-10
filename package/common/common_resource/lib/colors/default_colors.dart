import 'package:material_ui/material_ui.dart';

enum DefaultColors {
  main(Color(0xff5223ff), WidgetStatePropertyAll(Color(0xff5223ff))),
  buttonOn(Color(0xff5223ff), WidgetStatePropertyAll(Color(0xff5223ff))),
  buttonOff(Color(0xffffffff), WidgetStatePropertyAll(Color(0xffffffff))),
  textOn(Color(0xffffffff), WidgetStatePropertyAll(Color(0xffffffff))),
  textOff(Color(0xff000000), WidgetStatePropertyAll(Color(0xff000000)));

  const DefaultColors(
    this.color,
    this.property,
  );

  final Color color;
  final WidgetStatePropertyAll<Color> property;
}
