import 'package:common_base/screen/base_screen.dart';
import 'package:common_model/common/permission/permission_type.dart';
import 'package:common_model/common/router/router_data.dart';
import 'package:common_resource/image/background_images.dart';
import 'package:common_resource/strings/messages.dart';
import 'package:common_ui/dialog/common_alert_dialog.dart';
import 'package:common_ui/text/common_text.dart';
import 'package:common_util/app_config.dart';
import 'package:common_util/url_launcher/url_launcher_util.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'bloc/splash_bloc.dart';
import 'bloc/splash_bloc_event.dart';
import 'bloc/splash_bloc_state.dart';

class SplashScreen extends BaseScreen {
  const SplashScreen({super.key});

  @override
  BaseScreenState<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends BaseScreenState<SplashScreen> {
  late SplashBloc _splashBloc;

  @override
  bool get backPressEnable => false;

  // BlocConsumer.listener는 초기 상태에서 호출되지 않으므로 첫 이벤트는 여기서 보낸다.
  // _splashBloc은 bindDependencies(didChangeDependencies)에서 할당되므로 첫 프레임 이후에 보낸다.
  @override
  void initScreen() {
    WidgetsBinding.instance.addPostFrameCallback(
      (_) => _splashBloc.add(SplashGetPackageInfoEvent()),
    );
  }

  @override
  void bindDependencies() {
    _splashBloc = context.read<SplashBloc>();
  }

  @override
  void disposeScreen() {}

  @override
  Widget childWidget(BuildContext context) => Stack(
    fit: StackFit.loose,
    children: [
      Align(
        alignment: Alignment.center,
        child: BackgroundImages.getBackgroundImage(
          height: null,
          width: null,
          BackgroundImages.bgSplash,
          fit: BoxFit.fitWidth,
        ),
      ),
      Align(
        alignment: Alignment.bottomCenter,
        child: Container(
          height: 120,
          alignment: Alignment.topCenter,
          child: BlocConsumer<SplashBloc, SplashBlocState>(
            listener: (context, state) {
              if (state is SplashSuccessPackageInfoState) {
                AppConfig.packageInfo = state.packageInfo;
                _splashBloc.add(SplashGetServerInfoEvent());
              } else if (state is SplashErrorPackageInfoState) {
                showAlertDialog(
                  dialog: CommonAlertDialog(
                    content: errorInitialApp,
                    rightButtonAction: () => finishApp,
                  ),
                );
              } else if (state is SplashCompleteGetServerInfoState) {
                AppConfig.currentServerName = state.serverName;
                AppConfig.serverList = state.serverList;
                _splashBloc.add(SplashCheckUpdateEvent());
              } else if (state is SplashCheckedUpdateState) {
                if (state.update) {
                  showAlertDialog(
                    dialog: CommonAlertDialog(
                      titleText: updateTitle,
                      content: forceUpdateContent,
                      rightButtonText: update,
                      rightButtonAction: () => goStore(),
                    ),
                  );
                } else {
                  _splashBloc.add(
                    SplashCheckNotificationPermissionEvent(
                      types: [PermissionType.notification],
                    ),
                  );
                }
              } else if (state is SplashSuccessNotificationPermissionState) {
                _splashBloc.add(SplashGetTokenEvent());
              } else if (state is SplashErrorNotificationPermissionState) {
                _splashBloc.add(SplashGetTokenEvent());
              } else if (state is SplashSuccessTokenState) {
                AppConfig.token = state.token;
                _splashBloc.add(SplashCompleteInitialEvent());
              } else if (state is SplashErrorTokenState) {
                showAlertDialog(
                  dialog: CommonAlertDialog(
                    content: errorToken,
                    rightButtonAction: () => finishApp,
                  ),
                );
              } else if (state is SplashCompleteInitialState) {
                screenGo(RouterData.mainWeb.path);
              }
            },
            builder: (context, state) {
              String message = '';
              if (state is SplashInitialState) {
                message = checkInitialApp;
              } else if (state is SplashGetPackageInfoState) {
                message = getPackageInfo;
              } else if (state is SplashGetServerInfoState) {
                message = getServerInfo;
              } else if (state is SplashCheckUpdateState) {
                message = checkUpdateInfo;
              } else if (state is SplashCheckNotificationPermissionState) {
                message = checkPermissionUse;
              } else if (state is SplashGetTokenState) {
                message = checkToken;
              } else if (state is SplashCompleteInitialState) {
                message = completeInitialApp;
              }
              return CommonText(message, fontWeight: FontWeight.bold);
            },
          ),
        ),
      ),
    ],
  );
}
