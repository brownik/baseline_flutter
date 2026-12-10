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

  // 상태바 스타일은 아래 화면(BaseScreen)의 AnnotatedRegion이 정한다.
  // 이전에는 여기서 검은 배경·흰 아이콘으로 덮어써 Android 15+에서 아이콘이 보이지 않았다.
  void initDialog() {}

  Future<void> onBackPressed(context) async {
    Navigator.of(context).pop();
  }

  Widget childWidget(BuildContext context);
}
