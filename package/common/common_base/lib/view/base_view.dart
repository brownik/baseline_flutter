import 'package:material_ui/material_ui.dart';
import 'package:restart_app/restart_app.dart';

import 'dialog/base_dialog.dart';

abstract class BaseView extends StatefulWidget {
  const BaseView({super.key});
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
  void didChangeDependencies() {
    super.didChangeDependencies();

    bindDependencies();
  }

  @override
  void dispose() {
    super.dispose();
    disposeView();
  }

  void initView() {}

  void disposeView() {}

  void onAddPostFrameCallback(Duration duration) {}

  void bindDependencies();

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
}
