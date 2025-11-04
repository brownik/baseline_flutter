import 'package:common_ui/dropdown/base/base_dropdown_item.dart';

class ServerDropdownItem extends BaseDropdownItem<(String, String)> {
  const ServerDropdownItem({
    super.key,
    required super.value,
    required super.child,
    super.onTap,
  });
}
