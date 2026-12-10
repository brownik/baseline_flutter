import 'package:common_base/view/dialog/base_dialog.dart';
import 'package:common_resource/strings/messages.dart';
import 'package:common_ui/text/common_text.dart';
import 'package:material_ui/material_ui.dart';

class CommonConfirmDialog extends BaseDialog {
  CommonConfirmDialog({
    super.key,
    super.titleText,
    super.content,
    super.leftButtonText,
    super.leftButtonAction,
    super.rightButtonText,
    super.rightButtonAction,
  });

  @override
  bool get fullScreen => false;

  @override
  bool get backPressEnable => false;

  @override
  Widget childWidget(BuildContext context) {
    final List<Widget> actions = [];
    late final Text? titleWidget;
    late final Text? contentWidget;
    final TextButton? leftButtonWidget;
    final TextButton? rightButtonWidget;

    titleWidget = CommonText(titleText ?? alarm);
    contentWidget = CommonText(content ?? 'ConfirmDialog');
    leftButtonWidget = TextButton(
      onPressed: () {
        leftButtonAction?.call();
        Navigator.of(context).pop(false);
      },
      child: CommonText(leftButtonText ?? cancel),
    );
    actions.add(leftButtonWidget);

    rightButtonWidget = TextButton(
      onPressed: () {
        rightButtonAction?.call();
        Navigator.of(context).pop(true);
      },
      child: CommonText(rightButtonText ?? confirm),
    );
    actions.add(rightButtonWidget);

    return AlertDialog(
      alignment: Alignment.center,
      title: titleWidget,
      content: contentWidget,
      actions: actions,
      actionsAlignment: MainAxisAlignment.spaceEvenly,
    );
  }
}
