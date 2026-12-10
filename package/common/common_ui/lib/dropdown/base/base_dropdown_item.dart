import 'package:material_ui/material_ui.dart';

abstract class BaseDropdownItem<T> extends DropdownMenuItem<T> {
  const BaseDropdownItem({
    super.key,
    required super.value,
    required super.child,
    super.onTap,
    super.enabled = true,
    super.alignment = AlignmentDirectional.centerStart,
  });

  void initView() {}

  @override
  Widget build(BuildContext context) {
    initView();

    return super.build(context);
  }
}
