import 'package:common_base/view/base_view.dart';
import 'package:common_ui/dropdown/base/base_dropdown_item.dart';
import 'package:material_ui/material_ui.dart';

abstract class BaseDropdownButton<T> extends BaseView {
  const BaseDropdownButton({
    super.key,
    required this.data,
    required this.onChanged,
    this.onTap,
    this.hint,
    this.dropdownColor,
  });

  final List<T> data;
  final ValueChanged<T?>? onChanged;
  final VoidCallback? onTap;
  final Widget? hint;
  final Color? dropdownColor;
}

abstract class BaseDropdownButtonState<T, U extends BaseDropdownButton<T>>
    extends BaseViewState<U> {
  List<BaseDropdownItem<T>> get items;

  @override
  void bindDependencies() {}

  @override
  Widget childWidget(BuildContext context) => DropdownButton<T>(
    hint: widget.hint,
    items: items,
    onChanged: widget.onChanged,
    onTap: widget.onTap,
    underline: SizedBox.shrink(),
    dropdownColor: widget.dropdownColor ?? Colors.transparent,
    padding: EdgeInsets.zero,
    // isExpanded: true,
  );
}
