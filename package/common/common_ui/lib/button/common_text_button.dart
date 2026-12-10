import 'package:common_base/view/base_view.dart';
import 'package:common_resource/colors/default_colors.dart';
import 'package:common_ui/text/common_text.dart';
import 'package:material_ui/material_ui.dart';

class CommonTextButton extends BaseView {
  const CommonTextButton({
    super.key,
    this.onPressed,
    this.buttonText,
    this.fontSize,
    this.color,
    this.backgroundColor,
    this.fontWeight,
  });

  final VoidCallback? onPressed;
  final String? buttonText;
  final double? fontSize;
  final Color? color;
  final Color? backgroundColor;
  final FontWeight? fontWeight;

  @override
  BaseViewState<CommonTextButton> createState() => _CommonTextButtonState();
}

class _CommonTextButtonState extends BaseViewState<CommonTextButton> {
  late TextStyle textStyle;
  late ButtonStyle buttonStyle;

  @override
  void bindDependencies() {}

  @override
  void initView() {
    textStyle = widget.onPressed == null
        ? TextStyle(
            color: Colors.grey.shade600,
            backgroundColor: Colors.transparent,
          )
        : TextStyle(
            color: DefaultColors.textOn.color,
            backgroundColor: Colors.transparent,
          );
  }

  @override
  Widget childWidget(BuildContext context) => TextButton(
    onPressed: widget.onPressed,
    child: CommonText(
      widget.buttonText ?? '',
      fontSize: widget.fontSize ?? 16,
      backgroundColor: widget.backgroundColor ?? Colors.transparent,
      fontWeight: widget.fontWeight ?? FontWeight.normal,
      color: widget.color,
    ),
  );
}
