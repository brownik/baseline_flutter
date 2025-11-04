import 'base/base_dropdown_item.dart';

class CommonDropdownItem extends BaseDropdownItem<String> {
  const CommonDropdownItem({
    super.key,
    required super.value,
    required super.child,
    super.onTap,
  });
}
