import 'package:common_ui/dropdown/base/base_dropdown_button.dart';
import 'package:common_ui/dropdown/base/base_dropdown_item.dart';
import 'package:common_ui/dropdown/common_dropdown_item.dart';
import 'package:common_ui/text/common_text.dart';

class CommonDropdownButton extends BaseDropdownButton<String> {
  const CommonDropdownButton({
    super.key,
    required super.data,
    required super.onChanged,
    super.onTap,
    super.hint,
    super.dropdownColor,
  });

  @override
  BaseDropdownButtonState<String, CommonDropdownButton> createState() =>
      _CommonDropdownButtonState();
}

class _CommonDropdownButtonState
    extends BaseDropdownButtonState<String, CommonDropdownButton> {
  @override
  List<BaseDropdownItem<String>> get items => widget.data
      .map(
        (e) => CommonDropdownItem(
          value: e,
          child: CommonText(e),
        ),
      )
      .toList();
}
