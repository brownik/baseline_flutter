import 'dart:async';

import 'package:common_model/common/app_config/app_config_data.dart';
import 'package:common_model/common/bridge/bridge_data.dart';
import 'package:common_model/common/permission/permission_type.dart';
import 'package:common_model/common/permission/request/request_permission_data.dart';
import 'package:common_model/common/sign_in/sign_in_data.dart';
import 'package:common_model/common/user/user_info_data.dart';
import 'package:common_model/social/kakao/share/template/kakao_share_template_data.dart';
import 'package:common_model/social/social_type.dart';
import 'package:common_model/social/type/social_type_data.dart';
import 'package:common_model/util/file/download/request/download_request_data.dart';
import 'package:common_model/util/image/request/request_image_data.dart';
import 'package:common_model/util/image/response/response_image_data.dart';
import 'package:common_model/util/location/location_data.dart';
import 'package:common_resource/strings/messages.dart';
import 'package:common_ui/dialog/common_alert_dialog.dart';
import 'package:common_ui/dialog/common_confirm_dialog.dart';
import 'package:common_ui/dialog/custom_dialog.dart';
import 'package:common_ui/etc/common_progress_indicator.dart';
import 'package:common_ui/text/common_text.dart';
import 'package:common_util/app_config.dart';
import 'package:common_util/app_link_util.dart';
import 'package:common_util/base_log.dart';
import 'package:common_util/common_toast.dart';
import 'package:common_util/extension/string_extension.dart';
import 'package:common_util/geo_location_util.dart';
import 'package:common_util/image_util.dart';
import 'package:common_util/url_launcher/url_launcher_util.dart';
import 'package:core_data/usecase/common/app_link/bloc/app_link_bloc.dart';
import 'package:core_data/usecase/common/app_link/bloc/app_link_bloc_event.dart';
import 'package:core_data/usecase/common/app_link/bloc/app_link_bloc_state.dart';
import 'package:core_data/usecase/common/external_link/cubit/open_external_link_cubit.dart';
import 'package:core_data/usecase/common/permission/cubit/permission_cubit.dart';
import 'package:core_data/usecase/common/permission/cubit/permission_cubit_state.dart';
import 'package:core_data/usecase/common/preferences/cubit/preferences_cubit.dart';
import 'package:core_data/usecase/common/preferences/cubit/preferences_cubit_state.dart';
import 'package:core_data/usecase/social/open_map/cubit/open_map_cubit.dart';
import 'package:core_data/usecase/social/open_map/cubit/open_map_cubit_state.dart';
import 'package:core_data/usecase/social/share/cubit/share_cubit.dart';
import 'package:core_data/usecase/social/share/cubit/share_cubit_state.dart';
import 'package:core_data/usecase/social/sign/bloc/sign_bloc.dart';
import 'package:core_data/usecase/social/sign/bloc/sign_bloc_event.dart';
import 'package:core_data/usecase/social/sign/bloc/sign_bloc_state.dart';
import 'package:core_data/usecase/util/file/bloc/download/file_download_bloc.dart';
import 'package:core_data/usecase/util/file/bloc/download/file_download_bloc_event.dart';
import 'package:core_data/usecase/util/file/bloc/download/file_download_bloc_state.dart';
import 'package:core_data/usecase/util/image/bloc/image_bloc.dart';
import 'package:core_data/usecase/util/image/bloc/image_bloc_event.dart';
import 'package:core_data/usecase/util/image/bloc/image_bloc_state.dart';
import 'package:feature_web/ui/cubit/main_web/main_web_cubit.dart';
import 'package:feature_web/ui/cubit/main_web/main_web_cubit_state.dart';
import 'package:feature_web/ui/dialog/web/sub_web_dialog.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_inappwebview/flutter_inappwebview.dart';
import 'package:get_it/get_it.dart';

import '../util/receive_bridge_key.dart';
import '../util/send_bridge_key.dart';
import 'base/base_web_screen.dart';

class MainWebScreen extends BaseWebScreen {
  const MainWebScreen({super.key, super.callback, super.handler});

  @override
  BaseWebScreenState<MainWebScreen> createState() => _MainWebScreenState();
}

class _MainWebScreenState extends BaseWebScreenState<MainWebScreen> {
  @override
  bool get backPressEnable => true;

  late MainWebCubit _mainWebCubit;
  late PermissionCubit _permissionBloc;
  late AppLinkBloc _appLinkBloc;
  late ImageBloc _imageBloc;
  late FileDownloadBloc _fileDownloadBloc;
  late ShareCubit _shareCubit;
  late SignBloc _signBloc;
  late OpenMapCubit _openMapCubit;

  @override
  void initWebScreen() {
    setRotatable(false);

    headers['isApp'] = 'Y';

    _mainWebCubit = context.read<MainWebCubit>();
    _permissionBloc = context.read<PermissionCubit>();
    _appLinkBloc = context.read<AppLinkBloc>();
    _imageBloc = context.read<ImageBloc>();
    _fileDownloadBloc = context.read<FileDownloadBloc>();
    _shareCubit = context.read<ShareCubit>();
    _signBloc = context.read<SignBloc>();
    _openMapCubit = context.read<OpenMapCubit>();

    _observeBloc();
  }

  @override
  void disposeWebScreen() {}

  @override
  Widget childWidget(BuildContext context) => MultiBlocListener(
    listeners: [
      BlocListener<MainWebCubit, MainWebCubitState>(
        listener: (_, state) {
          if (state is MainWebInitialState) {
            if (state.progress >= 100) {
              _mainWebCubit.onLoadStop();
            }
          }
        },
      ),
      BlocListener<PreferencesCubit, PreferencesCubitState>(
        listener: (context, state) {
          if (state is PreferencesErrorState) {
            showErrorDialog(state.error);
          }
        },
      ),
      BlocListener<PermissionCubit, PermissionCubitState>(
        listener: (context, state) {
          if (state is PermissionErrorState) {
            showErrorDialog(state.error);
          }
        },
      ),
      BlocListener<AppLinkBloc, AppLinkBlocState>(
        listener: (_, state) {
          if (state is AppLinkSuccessState) {
            _handleAppLink(state.uri);
          } else if (state is AppLinkDoneState) {}
        },
      ),
      BlocListener<ImageBloc, ImageBlocState>(
        listener: (_, state) async {
          if (state is ImageResponseState) {
            if (state.limit < state.images.length) {
              CommonToast.makeToast(exceedImageCount(state.limit));
            } else {
              final responseData = ResponseImageData(
                returnType: state.returnType,
                imageList: state.images,
              );
              final sendData = BridgeData(
                key: SendBridgeKey.sendImage.key,
                data: responseData.toJson(),
              ).toJson();
              sendBridge(data: sendData);
            }
          } else if (state is ImageErrorState) {
            CommonToast.makeToast(errorImage(state.typeName));
          }
        },
      ),
      BlocListener<FileDownloadBloc, FileDownloadBlocState>(
        listener: (_, state) async {
          if (state is FileDownloadWaitState) {
            if (state.completeData != null) {
              _fileDownloadBloc.add(
                FileDownloadUpdateEvent(completeData: state.completeData!),
              );
            } else if (state.list.isNotEmpty) {
              _fileDownloadBloc.add(FileDownloadStartEvent(list: state.list));
            }
          } else if (state is FileDownloadErrorState) {
            _fileDownloadBloc.add(
              FileDownloadUpdateEvent(errorData: state.errorData),
            );
          }
        },
      ),
      BlocListener<ShareCubit, ShareCubitState>(
        listener: (_, state) {
          if (state is ShareErrorState) {
            showErrorDialog(state.error);
          }
        },
      ),
      BlocListener<SignBloc, SignBlocState>(
        listener: (_, state) {
          if (state is SignInCompleteState) {
            AppConfig.userInfo = state.userInfoData;
          } else if (state is SignInSuccessState) {
            _handleSignIn(state.signInData);
          } else if (state is SignInErrorState) {
            showErrorDialog(state.error);
          } else if (state is SignOutSuccessState) {
            AppConfig.userInfo = null;
          }
        },
      ),
      BlocListener<OpenMapCubit, OpenMapCubitState>(
        listener: (_, state) {
          if (state is OpenMapErrorState) {
            showErrorDialog(state.error);
          }
        },
      ),
    ],
    child: Stack(
      children: [
        inAppWebView,
        BlocBuilder<MainWebCubit, MainWebCubitState>(
          builder: (_, state) {
            if (state is MainWebInitialState) {
              return commonProgressIndicator(
                message: !initOnPageFinished
                    ? '로딩 중...(${state.progress}%)'
                    : null,
              );
            } else {
              return SizedBox.shrink();
            }
          },
        ),
      ],
    ),
  );

  @override
  void setInitialUrlRequest() {
    final urlRequest = getUrlRequest(AppConfig.mainUrl, headers: headers);
    BaseLog.debugLog('initialUrlRequest: $urlRequest');
    initialUrlRequest = urlRequest;
  }

  @override
  Future<JsAlertResponse?> onJsAlert(JsAlertRequest request) async {
    await showAlertDialog(dialog: CommonAlertDialog(content: request.message));
    return JsAlertResponse(
      handledByClient: true,
      action: JsAlertResponseAction.CONFIRM,
    );
  }

  @override
  Future<JsConfirmResponse?> onJsConfirm(JsConfirmRequest request) async {
    final result = await showConfirmDialog(
      dialog: CommonConfirmDialog(content: request.message),
    );

    return JsConfirmResponse(
      handledByClient: true,
      action: result
          ? JsConfirmResponseAction.CONFIRM
          : JsConfirmResponseAction.CANCEL,
    );
  }

  @override
  Future<dynamic> addJavaScriptHandlerCallback(dynamic data) async {
    super.addJavaScriptHandlerCallback(data);
    final jsonData = data.toString().safeJsonCast();
    BridgeData message = BridgeData(key: '');
    message = BridgeData.fromJson(jsonData!);
    BaseLog.debugLog('onMessageReceived: $message');
    switch (ReceiveBridgeKey.getKey(message.key)) {
      case ReceiveBridgeKey.appConfig:
        return BridgeData(
          key: SendBridgeKey.appConfig.key,
          data: AppConfigData(
            version: AppConfig.packageInfo.versionName,
            os: AppConfig.os,
            token: AppConfig.token,
          ).toJson(),
        ).toJson();
      case ReceiveBridgeKey.showExitMessage:
        CommonToast.makeToast(suggestBackPressed);
        break;
      case ReceiveBridgeKey.exitApp:
        finishApp;
        break;
      case ReceiveBridgeKey.updateApp:
        showAlertDialog(
          dialog: CommonConfirmDialog(
            titleText: updateTitle,
            content: requireUpdateContent,
            leftButtonText: cancel,
            rightButtonText: update,
            rightButtonAction: () => goStore(),
          ),
        );
        break;
      case ReceiveBridgeKey.getPermission:
        final needPermissions = RequestPermissionData.fromJson(message.data);
        final result = await _permissionBloc.requestPermission(
          needPermissions.permissionNames,
        );
        return result?.toJson();
      case ReceiveBridgeKey.openSettings:
        await _permissionBloc.openSettings();
      case ReceiveBridgeKey.signIn:
        final typeData = SocialTypeData.fromJson(message.data);
        _signBloc.add(
          TrySignInEvent(socialType: SocialType.getType(typeData.type)),
        );
        break;
      case ReceiveBridgeKey.signInSuccess:
        final userInfoData = UserInfoData.fromJson(message.data);
        _signBloc.add(SignInCompleteEvent(userInfoData: userInfoData));
        break;
      case ReceiveBridgeKey.signOut:
        final typeData = SocialTypeData.fromJson(message.data);
        _signBloc.add(
          TrySignOutEvent(socialType: SocialType.getType(typeData.type)),
        );
        break;
      case ReceiveBridgeKey.shareSns:
        break;
      case ReceiveBridgeKey.kakaoShare:
        final receiveData = KakaoShareTemplateData.fromJson(message.data);
        _shareCubit.requireShare(SocialType.kakao, receiveData);
        break;
      case ReceiveBridgeKey.getImage:
        final receiveData = RequestImageData.fromJson(message.data);
        final type = PickerType.map[receiveData.type] ?? PickerType.camera;
        List<PermissionType> needPermission = [];
        switch (type) {
          case PickerType.camera:
            needPermission.add(PermissionType.camera);
            break;
          case PickerType.gallery:
            needPermission.add(PermissionType.gallery);
        }
        final result = await _permissionBloc.requestPermission(
          needPermission.map((type) => type.name).toList(),
        );
        if (result != null) {
          if (result.granted) {
            _imageBloc.add(
              GetImageEvent(
                returnType: receiveData.returnType,
                type: type,
                limit: receiveData.limit,
              ),
            );
          } else {
            showPermissionDialog(context, result.deniedList!);
          }
        }
        break;
      case ReceiveBridgeKey.getLocation:
        final serviceEnabled = await GeoLocatorUtil.isLocationServiceEnabled;
        LocationData locationData = LocationData(
          latitude: '0.0',
          longitude: '0.0',
        );
        if (serviceEnabled) {
          final result = await _permissionBloc.requestPermission([
            PermissionType.location.name,
          ]);
          if (result != null) {
            if (result.granted) {
              final position = await GeoLocatorUtil.getCurrentPosition;
              locationData = LocationData(
                latitude: position.latitude.toString(),
                longitude: position.longitude.toString(),
              );

              sendBridge(
                data: BridgeData(
                  key: SendBridgeKey.sendLocation.key,
                  data: locationData.toJson(),
                ).toJson(),
              );
            } else {
              showPermissionDialog(context, result.deniedList!);
            }
          }
        }
        break;
      case ReceiveBridgeKey.fileDownload:
        final downloadData = DownloadRequestData.fromJson(message.data);
        final confirm = await showConfirmDialog(
          dialog: CommonConfirmDialog(content: suggestFileDownload),
        );
        if (confirm) {
          _fileDownloadBloc.add(
            FileDownloadUpdateEvent(
              newData: downloadData.downloadRequestData(AppConfig.mainUrl),
            ),
          );
        }
        break;
      case ReceiveBridgeKey.openMap:
        final locationData = LocationData.fromJson(message.data);
        _openMapCubit.requireOpenMap(
          SocialType.getType(locationData.socialType ?? ''),
          locationData.latitude,
          locationData.longitude,
        );
        break;
    }
  }

  @override
  void onProgressChanged(int percent) {
    super.onProgressChanged(percent);
    _mainWebCubit.setLoadProgress(percent);
  }

  @override
  Future<void> onLoadStop(WebUri? uri) async {
    super.onLoadStop(uri);
    if (!initOnPageFinished) {
      var sendData = BridgeData(
        key: SendBridgeKey.appConfig.key,
        data: AppConfigData(
          version: AppConfig.packageInfo.versionName,
          os: AppConfig.os,
          token: AppConfig.token,
        ).toJson(),
      ).toJson();
      sendBridge(data: sendData);
      _handleAppLink(AppLinkUtil.initialLink);
      AppLinkUtil.initialLink = null;
      initOnPageFinished = true;
    }
  }

  @override
  Future<NavigationActionPolicy?> shouldOverrideUrlLoading(
    NavigationAction action,
  ) async {
    final path = action.request.url?.rawValue ?? '';
    BaseLog.debugLog('shouldOverrideUrlLoading: $path');

    if (path.startsWith('https://naver.com/')) {
      return NavigationActionPolicy.CANCEL;
    }

    return NavigationActionPolicy.ALLOW;
  }

  @override
  Future<bool?> onCreateWindow(CreateWindowAction action) async {
    BaseLog.debugLog('onCreateWindow: $action');
    final result = await showGeneralDialog(
      context: context,
      barrierColor: Colors.transparent,
      pageBuilder:
          (
            BuildContext context,
            Animation<double> animation,
            Animation<double> secondaryAnimation,
          ) => MultiBlocProvider(
            providers: [
              BlocProvider(create: (_) => GetIt.I<OpenExternalLinkCubit>()),
            ],
            child: SubWebDialog(windowId: action.windowId),
          ),
    );

    if (result != null) {
      var sendData = BridgeData(
        key: SendBridgeKey.returnOnCreateWindow.key,
        data: result,
      ).toJson();
      sendBridge(data: sendData);
    }
    return true;
  }

  void _observeBloc() {
    _appLinkBloc.streamAppLink(
      listen: (uri) {
        BaseLog.debugLog('streamAppLink.listen: $uri');
        _appLinkBloc.add(AppLinkListenEvent(uri: uri));
      },
      onError: (error) {
        BaseLog.debugLog('streamAppLink.onError: $error');
        _appLinkBloc.add(AppLinkListenEvent(error: error));
      },
      onDone: () {
        BaseLog.debugLog('streamAppLink.onDone');
        _appLinkBloc.add(AppLinkListenEvent(isDone: true));
      },
    );
  }

  void _handleAppLink(Uri? uri) {
    final url = uri?.queryParameters['url'];
    if (url != null) {
      loadUrl(url);
    }
  }

  void _handleSignIn(SignInData signData) {
    final data = SignInData(
      type: signData.type,
      id: signData.id,
      name: signData.name,
      accessToken: signData.accessToken,
      email: signData.email,
      token: AppConfig.token,
    );
    final sendData = BridgeData(
      key: 'onLoginSuccess',
      data: data.toJson(),
    ).toJson();
    sendBridge(data: sendData);
  }

  void showPermissionDialog(BuildContext context, List<String> deniedList) =>
      showConfirmDialog(
        dialog: CustomDialog(
          titleText: suggestPermissionGrant,
          contentWidget: Column(
            children: [
              CommonText(textAlign: TextAlign.center, suggestPermissionSetting),
              SizedBox(height: 8),
              CommonText(
                textAlign: TextAlign.center,
                fontSize: 18,
                deniedList
                    .map((e) => PermissionType.getType(e).description)
                    .join(','),
              ),
            ],
          ),
          leftButtonText: cancel,
          rightButtonText: setting,
          rightButtonAction: () {
            _permissionBloc.openSettings();
          },
        ),
      );
}
