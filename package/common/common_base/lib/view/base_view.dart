import 'package:flutter/material.dart';
import 'package:restart_app/restart_app.dart';

abstract class BaseView extends StatefulWidget {
  const BaseView({
    super.key,
  });
}

abstract class BaseViewState<T extends BaseView> extends State<T>
    with AutomaticKeepAliveClientMixin {
  @override
  bool get wantKeepAlive => true;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((duration) {
      onAddPostFrameCallback(duration);
    });

    initView();
  }

  @override
  void dispose() {
    super.dispose();
    disposeView();
  }

  void initView() {}

  void disposeView() {}

  void onAddPostFrameCallback(Duration duration) {}

  @override
  Widget build(BuildContext context) {
    super.build(context);
    return SafeArea(
      child: Material(
        color: Colors.transparent,
        surfaceTintColor: Colors.transparent,
        shadowColor: Colors.transparent,
        elevation: 0,
        child: childWidget(context),
      ),
    );
  }

  Widget childWidget(BuildContext context);

  get restartApp => Restart.restartApp();
}
