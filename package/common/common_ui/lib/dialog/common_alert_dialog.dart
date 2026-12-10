import 'package:common_base/view/dialog/base_dialog.dart';
import 'package:common_resource/colors/default_colors.dart';
import 'package:common_resource/strings/messages.dart';
import 'package:common_ui/text/common_text.dart';
import 'package:material_ui/material_ui.dart';

import '../button/common_text_button.dart';

class CommonAlertDialog extends BaseDialog {
  const CommonAlertDialog({
    super.key,
    super.titleText,
    super.content,
    super.rightButtonText,
    super.rightButtonAction,
  });

  @override
  bool get fullScreen => false;

  @override
  bool get backPressEnable => false;

  @override
  Widget childWidget(BuildContext context) {
    Text? titleWidget = null;
    Text? contentWidget = null;
    TextButton? rightButtonWidget = null;

    titleWidget = CommonText(
      titleText ?? alarm,
      fontSize: 18,
      fontWeight: FontWeight.bold,
    );
    contentWidget = CommonText(content ?? 'CommonAlert', fontSize: 16);
    rightButtonWidget = TextButton(
      onPressed: () {
        rightButtonAction?.call();
        Navigator.of(context).pop(true);
      },
      style: TextButton.styleFrom(
        alignment: Alignment.center,
        backgroundColor: DefaultColors.main.color,
        shadowColor: Colors.transparent,
        surfaceTintColor: Colors.transparent,
        overlayColor: Colors.transparent,
        elevation: 0,
      ),
      child: CommonText(rightButtonText ?? confirm, color: Colors.white),
    );
    return AlertDialog(
      alignment: Alignment.center,
      contentPadding: EdgeInsets.all(20),
      title: titleWidget,
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          contentWidget,
          SizedBox(height: 24),
          SizedBox(width: double.infinity, child: rightButtonWidget),
        ],
      ),
    );
  }
}
