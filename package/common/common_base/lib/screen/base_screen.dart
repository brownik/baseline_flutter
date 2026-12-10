import 'package:common_base/view/dialog/base_dialog.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:restart_app/restart_app.dart';

abstract class BaseScreen extends StatefulWidget {
  const BaseScreen({super.key, this.data, this.callback});

  final dynamic data;

  final Function(Map<String, dynamic>)? callback;
}

abstract class BaseScreenState<T extends BaseScreen> extends State<T>
    with WidgetsBindingObserver, AutomaticKeepAliveClientMixin {
  @override
  bool get wantKeepAlive => true;

  bool get backPressEnable;

  Color get backgroundColor => Colors.white;

  /// 상태바 영역에 칠할 색. 아이콘(Android)·글자(iOS) 색은 이 색의 밝기에 맞춰 자동으로 정해진다.
  /// Android 15+(edge-to-edge 강제)에서는 statusBarColor가 무시되므로 영역을 직접 칠한다.
  Color get statusBarAreaColor => backgroundColor;

  @override
  void initState() {
    super.initState();

    initScreen();

    WidgetsBinding.instance
      ..addObserver(this)
      ..addPostFrameCallback((duration) {
        onAddPostFrameCallback(duration);
      });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();

    bindDependencies();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    debugPrint('BaseLog: didChangeAppLifecycleState.state: ${state}');
    /**
     * minimize -> 복귀
        Android : X
        iOS : inactive -> resumed

     * background -> 복귀
        Android : inactive -> paused -> resumed
        iOS : inactive -> paused -> inactive -> resumed

     * background -> app kill
        Android : inactive -> pause -> X
        iOS : inactive -> paused -> detached
     **/
    switch (state) {
      case AppLifecycleState.resumed:
        onResumed();
        break;
      case AppLifecycleState.inactive:
        onInactive();
        break;
      case AppLifecycleState.paused:
        onPaused();
        break;
      case AppLifecycleState.detached:
        onDetached();
        break;
      case AppLifecycleState.hidden:
        onHidden();
        break;
    }

    super.didChangeAppLifecycleState(state);
  }

  @override
  Future<void> dispose() async {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
    disposeScreen();
  }

  void initScreen();

  void disposeScreen();

  void onAddPostFrameCallback(Duration duration) {}

  void bindDependencies();

  void onResumed() {}

  void onInactive() {}

  void onPaused() {}

  void onDetached() {}

  void onHidden() {}

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final areaColor = statusBarAreaColor;
    final isLightArea =
        ThemeData.estimateBrightnessForColor(areaColor) == Brightness.light;
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        // Android: 아이콘 색 / iOS: 상태바 배경 밝기(글자 색이 반대로 정해짐)
        statusBarIconBrightness: isLightArea ? Brightness.dark : Brightness.light,
        statusBarBrightness: isLightArea ? Brightness.light : Brightness.dark,
      ),
      child: ColoredBox(
        color: backgroundColor,
        child: Column(
          children: [
            ColoredBox(
              color: areaColor,
              child: SizedBox(
                width: double.infinity,
                height: MediaQuery.paddingOf(context).top,
              ),
            ),
            Expanded(
              child: SafeArea(
                top: false,
                child: Scaffold(
                  extendBodyBehindAppBar: true,
                  backgroundColor: backgroundColor,
                  body: PopScope(
                    canPop: false,
                    onPopInvokedWithResult: (didPop, result) async {
                      if (!didPop && backPressEnable) {
                        onBackPressed();
                      }
                    },
                    child: childWidget(context),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> onBackPressed() async {
    Navigator.of(context).pop();
  }

  Widget childWidget(BuildContext context);

  Future<Any?> screenPush<Any>(String location, {Object? extra}) async =>
      await context.push<Any>(location, extra: extra);

  void screenPushReplacement(String location, {Object? extra}) =>
      context.pushReplacement(location, extra: extra);

  void screenGo(String location, {Object? extra}) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.go(location, extra: extra);
    });
  }

  void screenPop<Any>(Any value) {
    if (context.canPop()) {
      context.pop(value);
    }
  }

  Future<void> showAlertDialog({
    required BaseDialog dialog,
    bool barrierDismissible = false,
  }) async {
    return showDialog(
      context: context,
      barrierDismissible: barrierDismissible,
      builder: (context) => dialog,
    );
  }

  Future<bool> showConfirmDialog({
    required BaseDialog dialog,
    bool barrierDismissible = false,
  }) async {
    final result = await showDialog<bool>(
      context: context,
      barrierDismissible: barrierDismissible,
      builder: (context) => dialog,
    );
    return result ?? false;
  }

  void showBottomDialog({
    required BaseDialog dialog,
    bool barrierDismissible = false,
    int duration = 300,
  }) => showGeneralDialog(
    context: context,
    barrierDismissible: barrierDismissible,
    transitionDuration: Duration(milliseconds: duration),
    pageBuilder: (_, firstAnim, __) {
      return dialog;
    },
    transitionBuilder: (_, firstAnim, __, child) {
      final tween = Tween(begin: Offset(0, 1), end: Offset.zero);
      return SlideTransition(
        position: tween.animate(
          CurvedAnimation(parent: firstAnim, curve: Curves.easeInOut),
        ),
        child: child,
      );
    },
  );

  void setRotatable(bool isRotatable) {
    if (isRotatable) {
      SystemChrome.setPreferredOrientations([
        DeviceOrientation.portraitUp,
        DeviceOrientation.portraitDown,
        DeviceOrientation.landscapeLeft,
        DeviceOrientation.landscapeRight,
      ]);
    } else {
      SystemChrome.setPreferredOrientations([
        DeviceOrientation.portraitUp,
        DeviceOrientation.portraitDown,
      ]);
    }
  }

  int checkFinishAppTime = 0;

  Future<void> get restartApp => Restart.restartApp();

  void checkFinishApp(Function(bool) callback) {
    final currentTime = DateTime.now().microsecondsSinceEpoch;
    final result = (currentTime - checkFinishAppTime) / 1000 <= 2000;
    if (result) {
      finishApp;
    } else {
      checkFinishAppTime = DateTime.now().microsecondsSinceEpoch;
      callback(result);
    }
  }

  void get finishApp => SystemNavigator.pop();
}
