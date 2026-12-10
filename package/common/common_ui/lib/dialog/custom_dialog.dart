import 'package:common_base/view/dialog/base_dialog.dart';
import 'package:common_resource/colors/default_colors.dart';
import 'package:common_resource/strings/messages.dart';
import 'package:common_ui/button/common_elevated_button.dart';
import 'package:common_ui/text/button_text.dart';
import 'package:common_ui/text/common_text.dart';
import 'package:material_ui/material_ui.dart';

class CustomDialog extends BaseDialog {
  CustomDialog({
    super.key,
    super.titleText,
    this.titleWidget,
    super.contentWidget,
    super.leftButtonText,
    super.rightButtonText,
    super.leftButtonAction,
    super.rightButtonAction,
  });

  final Widget? titleWidget;

  @override
  bool get fullScreen => false;

  @override
  bool get backPressEnable => false;

  @override
  Widget childWidget(BuildContext context) {
    final title = titleWidget != null
        ? titleWidget!
        : titleText != null
        ? CommonText(titleText!, fontWeight: FontWeight.bold, fontSize: 18)
        : SizedBox.shrink();

    final content = contentWidget != null ? contentWidget! : SizedBox.shrink();

    final leftButton = leftButtonText != null
        ? Expanded(
            child: CommonElevatedButton(
              buttonStyle: ButtonStyle(
                backgroundColor: DefaultColors.buttonOff.property,
              ),
              onPressed: () {
                leftButtonAction?.call();
                Navigator.of(context).pop(false);
              },
              child: ButtonText(leftButtonText ?? cancel, onOff: false),
            ),
          )
        : null;

    final rightButton = rightButtonText != null
        ? Expanded(
            child: CommonElevatedButton(
              buttonStyle: ButtonStyle(
                backgroundColor: rightButtonAction != null
                    ? DefaultColors.buttonOn.property
                    : DefaultColors.buttonOff.property,
              ),
              onPressed: () {
                rightButtonAction?.call();
              },
              child: ButtonText(
                rightButtonText ?? confirm,
                onOff: rightButtonAction != null,
              ),
            ),
          )
        : null;

    final titleContainer = Column(
      mainAxisSize: MainAxisSize.min,
      children: [title],
    );

    final contentContainer = Column(
      mainAxisSize: MainAxisSize.min,
      children: [SizedBox(height: 12), content],
    );

    final buttonContainer = leftButton != null || rightButton != null
        ? Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              SizedBox(height: 24),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  leftButton ?? SizedBox.shrink(),
                  SizedBox(width: 12),
                  rightButton ?? SizedBox.shrink(),
                ],
              ),
            ],
          )
        : SizedBox.shrink();

    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: fullScreen
          ? EdgeInsets.zero
          : EdgeInsets.symmetric(horizontal: 40),
      child: Center(
        child: Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: backgroundColor,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Column(
            mainAxisSize: fullScreen ? MainAxisSize.max : MainAxisSize.min,
            children: [
              fullScreen
                  ? Align(alignment: Alignment.topCenter, child: titleContainer)
                  : titleContainer,
              fullScreen ? Expanded(child: contentContainer) : contentContainer,
              fullScreen
                  ? Align(
                      alignment: Alignment.bottomCenter,
                      child: buttonContainer,
                    )
                  : buttonContainer,
            ],
          ),
        ),
      ),
    );
  }
}
