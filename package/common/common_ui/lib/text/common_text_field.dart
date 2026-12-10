import 'package:common_base/view/base_view.dart';
import 'package:material_ui/material_ui.dart';

import '../etc/common_decoration.dart';

class CommonTextField extends BaseView {
  const CommonTextField({
    super.key,
    this.expands = false,
    this.enabled = true,
    this.keyboardType = TextInputType.text,
    this.decoration,
    this.maxLength,
    this.buildCounter,
    this.maxLines,
    this.onChanged,
    this.fillColor,
    this.labelText,
    this.hintText,
    this.hintStyle,
    this.borderSide,
    this.borderRadius,
    this.gapPadding,
    this.controller,
    this.focusNode,
    this.contentPadding,
    this.fontSize,
  });

  final bool expands;
  final bool enabled;
  final InputDecoration? decoration;
  final TextInputType? keyboardType;
  final int? maxLength;
  final InputCounterWidgetBuilder? buildCounter;
  final int? maxLines;
  final Function(String)? onChanged;
  final Color? fillColor;
  final String? labelText;
  final String? hintText;
  final TextStyle? hintStyle;
  final BorderSide? borderSide;
  final BorderRadius? borderRadius;
  final double? gapPadding;
  final TextEditingController? controller;
  final FocusNode? focusNode;
  final EdgeInsetsGeometry? contentPadding;
  final double? fontSize;

  @override
  BaseViewState<CommonTextField> createState() => _CommonTextFieldState();
}

class _CommonTextFieldState extends BaseViewState<CommonTextField> {
  @override
  void bindDependencies() {}

  @override
  Widget childWidget(BuildContext context) => TextField(
    expands: widget.expands,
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
    decoration:
        widget.decoration ??
        commonInputDecoration(
          fillColor: widget.fillColor,
          labelText: widget.labelText,
          hintText: widget.hintText,
          hintStyle: widget.hintStyle,
          contentPadding: widget.contentPadding,
        ),
    controller: widget.controller,
    focusNode: widget.focusNode,
    style: TextStyle(decorationThickness: 0, fontSize: widget.fontSize),
  );
}
