import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

abstract class BaseDialog extends StatelessWidget {
  final String? titleText;
  final String? content;
  final Widget? contentWidget;
  final String? leftButtonText;
  final String? rightButtonText;
  final VoidCallback? leftButtonAction;
  final VoidCallback? rightButtonAction;

  const BaseDialog({
    super.key,
    this.titleText,
    this.content,
    this.contentWidget,
    this.leftButtonText,
    this.rightButtonText,
    this.leftButtonAction,
    this.rightButtonAction,
  });

  bool get fullScreen;

  bool get backPressEnable;

  Color get backgroundColor => Colors.white;

  @override
  Widget build(BuildContext context) {
    initDialog();

    if (fullScreen) {
      return SafeArea(
        child: Scaffold(
          backgroundColor: backgroundColor,
          body: PopScope(
            canPop: false,
            onPopInvokedWithResult: (didPop, result) async {
              if (!didPop && backPressEnable) {
                onBackPressed(context);
              }
            },
            child: childWidget(context),
          ),
        ),
      );
    } else {
      return childWidget(context);
    }
  }

  void initDialog() {
    SystemChrome.setSystemUIOverlayStyle(
      SystemUiOverlayStyle(
        statusBarColor: Colors.black,
        statusBarIconBrightness: Brightness.light,
      ),
    );
  }

  Future<void> onBackPressed(context) async {
    Navigator.of(context).pop();
  }

  Widget childWidget(BuildContext context);
}
