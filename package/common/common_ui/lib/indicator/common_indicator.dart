import 'package:material_ui/material_ui.dart';

Widget roundedIndicator({required int count, required int position}) => Row(
  mainAxisSize: MainAxisSize.min,
  spacing: 10,
  children: List.generate(
    count,
    (i) => Container(
      width: i == position ? 12 : 8,
      height: i == position ? 12 : 8,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: i == position ? Colors.white : Colors.white70,
      ),
      alignment: Alignment.center,
    ),
  ),
);
