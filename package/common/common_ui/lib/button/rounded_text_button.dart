import 'package:common_base/view/base_view.dart';
import 'package:common_ui/etc/common_style.dart';
import 'package:common_ui/text/common_text.dart';
import 'package:material_ui/material_ui.dart';

class RoundedTextButton extends BaseView {
  const RoundedTextButton({
    super.key,
    this.onPressed,
    this.buttonText,
    this.fontSize,
    this.color,
    this.backgroundColor,
    this.fontWeight,
    this.buttonStyle,
    this.radius,
    this.width,
    this.height,
    this.textStyle,
  });

  final VoidCallback? onPressed;
  final String? buttonText;
  final double? fontSize;
  final Color? color;
  final Color? backgroundColor;
  final FontWeight? fontWeight;
  final ButtonStyle? buttonStyle;
  final double? radius;
  final double? width;
  final double? height;
  final TextStyle? textStyle;

  @override
  BaseViewState<RoundedTextButton> createState() => _RoundedTextButtonState();
}

class _RoundedTextButtonState extends BaseViewState<RoundedTextButton> {
  @override
  void initView() {}

  @override
  void bindDependencies() {}

  @override
  Widget childWidget(BuildContext context) => TextButton(
    onPressed: widget.onPressed,
    style:
        widget.buttonStyle ??
        onButtonStyle(
          radius: widget.radius,
          width: widget.width,
          height: widget.height,
        ),
    child: CommonText(
      widget.buttonText ?? '',
      fontSize: widget.fontSize ?? 16,
      backgroundColor: widget.backgroundColor ?? Colors.transparent,
      fontWeight: widget.fontWeight ?? FontWeight.normal,
      style: widget.textStyle ?? onTextStyle,
      color: widget.color,
    ),
  );
}
