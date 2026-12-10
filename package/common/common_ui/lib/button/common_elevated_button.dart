import 'package:common_base/view/base_view.dart';
import 'package:material_ui/material_ui.dart';

class CommonElevatedButton extends BaseView {
  const CommonElevatedButton({
    super.key,
    this.onPressed,
    this.child,
    this.buttonStyle,
  });

  final VoidCallback? onPressed;
  final Widget? child;
  final ButtonStyle? buttonStyle;

  @override
  BaseViewState<CommonElevatedButton> createState() =>
      _CommonElevatedButtonState();
}

class _CommonElevatedButtonState extends BaseViewState<CommonElevatedButton> {
  late ButtonStyle buttonStyle;

  @override
  void bindDependencies() {}

  @override
  void initView() {
    buttonStyle =
        widget.buttonStyle ??
        ElevatedButton.styleFrom(
          alignment: Alignment.center,
          backgroundColor: Colors.transparent,
          shadowColor: Colors.transparent,
          surfaceTintColor: Colors.transparent,
          overlayColor: Colors.transparent,
          elevation: 0,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.zero),
          padding: EdgeInsets.zero,
        );
  }

  @override
  Widget childWidget(BuildContext context) => ElevatedButton(
    onPressed: widget.onPressed,
    style: buttonStyle,
    child: widget.child,
  );
}
