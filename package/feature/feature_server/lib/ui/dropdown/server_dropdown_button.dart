import 'package:common_ui/dropdown/base/base_dropdown_button.dart';
import 'package:common_ui/dropdown/base/base_dropdown_item.dart';
import 'package:common_ui/text/common_text.dart';
import 'package:feature_server/ui/dropdown/server_dropdown_item.dart';
import 'package:material_ui/material_ui.dart';

class ServerDropdownButton extends BaseDropdownButton<(String, String)> {
  const ServerDropdownButton({
    super.key,
    required super.onChanged,
    required super.data,
    super.hint,
    super.onTap,
    super.dropdownColor,
  });

  @override
  BaseDropdownButtonState<(String, String), ServerDropdownButton>
  createState() => _ServerDropdownButtonState();
}

class _ServerDropdownButtonState
    extends BaseDropdownButtonState<(String, String), ServerDropdownButton> {
  @override
  List<BaseDropdownItem<(String, String)>> get items => widget.data
      .map(
        (k) => ServerDropdownItem(
          value: k,
          child: CommonText(
            k.$1,
            color: Colors.white,
            fontWeight: FontWeight.bold,
            textAlign: TextAlign.center,
          ),
        ),
      )
      .toList();
}
