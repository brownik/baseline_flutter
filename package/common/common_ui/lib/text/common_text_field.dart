import 'package:common_base/view/base_view.dart';
import 'package:flutter/material.dart';

import '../etc/common_decoration.dart';

class CommonTextField extends BaseView {
  const CommonTextField({
    super.key,
    this.enabled = true,
    this.keyboardType = TextInputType.text,
    this.maxLength,
    this.buildCounter,
    this.maxLines,
    this.onChanged,
    this.labelText,
    this.borderSide,
    this.borderRadius,
    this.gapPadding,
    this.controller,
    this.focusNode,
  });

  final bool enabled;
  final TextInputType? keyboardType;
  final int? maxLength;
  final InputCounterWidgetBuilder? buildCounter;
  final int? maxLines;
  final Function(String)? onChanged;
  final String? labelText;
  final BorderSide? borderSide;
  final BorderRadius? borderRadius;
  final double? gapPadding;
  final TextEditingController? controller;
  final FocusNode? focusNode;

  @override
  BaseViewState<CommonTextField> createState() => _CommonTextFieldState();
}

class _CommonTextFieldState extends BaseViewState<CommonTextField> {
  @override
  Widget childWidget(BuildContext context) => TextField(
        enabled: widget.enabled,
        keyboardType: widget.keyboardType,
        maxLength: widget.maxLength,
        buildCounter: widget.buildCounter,
        maxLines: widget.maxLines,
        onChanged: (text) {
          if (widget.onChanged != null) {
            widget.onChanged!(text);
          }
        },
        decoration: commonInputDecoration(
          labelText: widget.labelText,
        ),
        controller: widget.controller,
        focusNode: widget.focusNode,
      );
}
