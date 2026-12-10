import 'dart:async';

import 'package:common_model/common/app_config/app_config_data.dart';

import 'package:common_model/common/bridge/bridge_data.dart';
import 'package:common_model/common/link/link_data.dart';
import 'package:common_model/common/permission/permission_type.dart';
import 'package:common_model/common/permission/request/request_permission_data.dart';
import 'package:common_model/common/preferences/preferences_data.dart';
import 'package:common_model/common/router/router_data.dart';
import 'package:common_model/common/sign_in/sign_in_data.dart';
import 'package:common_model/social/share/sns_share_data.dart';
import 'package:common_model/social/social_type.dart';
import 'package:common_model/social/type/social_type_data.dart';
import 'package:common_model/util/file/download/request/download_request_data.dart';
import 'package:common_model/util/image/request/request_image_data.dart';
import 'package:common_model/util/image_viewer/image_viewer_data.dart';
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
import 'package:core_data/usecase/firebase/cubit/firebase_cubit.dart';
import 'package:core_data/usecase/identity/restore_credential_use_case.dart';
import 'package:core_data/usecase/firebase/cubit/notification_tap/notification_tap_cubit.dart';
import 'package:core_data/usecase/firebase/cubit/notification_tap/notification_tap_cubit_state.dart';
import 'package:core_data/usecase/social/open_map/cubit/open_map_cubit.dart';
import 'package:core_data/usecase/social/open_map/cubit/open_map_cubit_state.dart';
import 'package:core_data/usecase/social/share/cubit/share_cubit.dart';
import 'package:core_data/usecase/social/share/cubit/share_cubit_state.dart';
import 'package:core_data/usecase/social/sign/cubit/sign_cubit.dart';
import 'package:core_data/usecase/social/sign/cubit/sign_cubit_state.dart';
import 'package:core_data/usecase/util/file/bloc/download/file_download_bloc.dart';
import 'package:core_data/usecase/util/file/bloc/download/file_download_bloc_event.dart';
import 'package:core_data/usecase/util/file/bloc/download/file_download_bloc_state.dart';
import 'package:core_data/usecase/util/image/cubit/image_cubit.dart';
import 'package:core_data/usecase/util/image/cubit/image_cubit_state.dart';
import 'package:feature_web/ui/cubit/main_web/main_web_cubit.dart';
import 'package:feature_web/ui/cubit/main_web/main_web_cubit_state.dart';
import 'package:feature_web/ui/dialog/web/sub_web_dialog.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:flutter_inappwebview/flutter_inappwebview.dart';

import 'receive_bridge_key.dart';
import 'send_bridge_key.dart';
import 'package:feature_web/ui/base/base_web_screen.dart';

class MainWebScreen extends BaseWebScreen {
  const MainWebScreen({super.key, super.callback, super.handler});

  @override
  BaseWebScreenState<MainWebScreen> createState() => _MainWebScreenState();
}

class _MainWebScreenState extends BaseWebScreenState<MainWebScreen> {
  @override
  bool get backPressEnable => true;

  late MainWebCubit _mainWebCubit;
  late FirebaseCubit _firebaseCubit;
  late PermissionCubit _permissionCubit;
  late PreferencesCubit _preferencesCubit;
  late AppLinkBloc _appLinkBloc;
  late ImageCubit _imageCubit;
  late FileDownloadBloc _fileDownloadBloc;
  late ShareCubit _shareCubit;
  late SignCubit _signCubit;
  late OpenMapCubit _openMapCubit;
  late OpenExternalLinkCubit _openExternalLinkCubit;
  late NotificationTapCubit _notificationTapCubit;

  StreamSubscription<Uri>? _appLinkSub;

  @override
  void initWebScreen() {
    setRotatable(false);
    // splash에서 토큰을 받지 못했으면 메인 진입 후 백그라운드로 한 번 더 시도한다 (실패해도 알리지 않음)
    WidgetsBinding.instance.addPostFrameCallback(
      (_) => _firebaseCubit.ensureFcmToken(),
    );
  }

  @override
  void bindDependencies() {
    _mainWebCubit = context.read<MainWebCubit>();
    _firebaseCubit = context.read<FirebaseCubit>();
    _permissionCubit = context.read<PermissionCubit>();
    _preferencesCubit = context.read<PreferencesCubit>();
    _appLinkBloc = context.read<AppLinkBloc>();
    _imageCubit = context.read<ImageCubit>();
    _fileDownloadBloc = context.read<FileDownloadBloc>();
    _shareCubit = context.read<ShareCubit>();
    _signCubit = context.read<SignCubit>();
    _openMapCubit = context.read<OpenMapCubit>();
    _openExternalLinkCubit = context.read<OpenExternalLinkCubit>();
    _notificationTapCubit = context.read<NotificationTapCubit>();

    _observeBloc();
  }

  @override
  void disposeWebScreen() {
    _appLinkSub?.cancel();
    _appLinkSub = null;
  }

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
      BlocListener<ImageCubit, ImageCubitState>(
        listener: (_, state) async {
          if (state is ImageErrorState) {
            CommonToast.makeToast(state.error ?? commonError);
          }
        },
      ),
      // 푸시 알림 탭 데이터를 웹으로 전달 (key와 형식은 프로젝트 웹 계약에 맞게 수정)
      BlocListener<NotificationTapCubit, NotificationTapCubitState>(
        listener: (context, state) {
          if (state is NotificationTapReceivedState) {
            sendBridge(
              data: BridgeData(
                key: SendBridgeKey.notificationTap.key,
                data: state.data,
              ).toJson(),
            );
          }
        },
      ),
      BlocListener<FileDownloadBloc, FileDownloadBlocState>(
        bloc: _fileDownloadBloc,
        listener: (_, state) async {
          if (state is FileDownloadErrorState) {
            CommonToast.makeToast(state.error);
          } else if (state is FileDownloadBusyState) {
            CommonToast.makeToast('이미 다운로드가 진행 중입니다.');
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
      BlocListener<SignCubit, SignCubitState>(
        listener: (_, state) {
          if (state is SignErrorState) {
            showErrorDialog(state.error);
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

  // ─── Bridge handler 정책 ───────────────────────────────────────────────
  // - 신규 handler는 `runBridgeHandler('<name>', () async { ... return BridgeResponse.xxx; })` 형태로 작성.
  //   → timeout, try/catch, 표준 응답 envelope(ok/data/error/reason)이 자동 적용.
  // - 비동기 작업을 시작했다면 반드시 결과를 return. void(break)는 fire-and-forget 케이스만.
  // - 외부 stream을 listen하는 경우 onError 핸들러를 반드시 등록(unhandled exception 방지).
  // - 기존 handler들은 웹과의 응답 형식 계약 호환을 위해 envelope 마이그레이션을 보류.
  // ───────────────────────────────────────────────────────────────────────
  @override
  Future<dynamic> addJavaScriptHandlerCallback(dynamic data) async {
    super.addJavaScriptHandlerCallback(data);
    final jsonData = data.toString().safeJsonCast();
    if (jsonData == null) {
      BaseLog.debugLog('addJavaScriptHandlerCallback: invalid JSON: $data');
      return null;
    }
    final BridgeData message = BridgeData.fromJson(jsonData);
    BaseLog.debugLog('onMessageReceived: $message');
    switch (ReceiveBridgeKey.getKey(message.key)) {
      case ReceiveBridgeKey.appConfig:
        // 페이지 로딩마다 오는 요청이라 토큰이 비어 있으면 조용히 재요청만 하고 다이얼로그는 띄우지 않는다.
        return AppConfigData(
          version: AppConfig.packageInfo.versionName,
          os: AppConfig.os,
          token: await _firebaseCubit.ensureFcmToken(
            timeout: const Duration(seconds: 5),
          ),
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
        final result = await _permissionCubit.requestPermission(
          needPermissions.permissionNames,
        );
        return result?.toJson();
      case ReceiveBridgeKey.openSettings:
        await _permissionCubit.openSettings();
      case ReceiveBridgeKey.getFcmToken:
        return await getFcmToken(context);
      case ReceiveBridgeKey.signIn:
        final typeData = SocialTypeData.fromJson(message.data);
        final socialData = await _signCubit.trySignIn(
          SocialType.getType(typeData.type),
        );

        final signInData = SignInData(
          type: typeData.type,
          email: socialData?.email,
          id: socialData?.id,
          name: socialData?.name,
          token: await getFcmToken(context),
          accessToken: socialData?.accessToken,
        );
        return signInData;
      case ReceiveBridgeKey.signInSuccess:
        _signCubit.signInSuccess();
        break;
      case ReceiveBridgeKey.signOut:
        final typeData = SocialTypeData.fromJson(message.data);
        _signCubit.trySignOut(SocialType.getType(typeData.type));
        break;
      case ReceiveBridgeKey.shareSns:
        final shareData = SnsShareData.fromJson(message.data);
        _shareCubit.requireShare(shareData.socialType, shareData.data);
        break;
      case ReceiveBridgeKey.getImage:
        final receiveData = RequestImageData.fromJson(message.data);
        final type = PickerType.getType(receiveData.type);
        List<PermissionType> needPermission = [];
        switch (type) {
          case PickerType.camera:
            needPermission.add(PermissionType.camera);
            break;
          case PickerType.gallery:
            needPermission.add(PermissionType.gallery);
        }
        final result = await _permissionCubit.requestPermission(
          needPermission.map((type) => type.name).toList(),
        );
        if (result == null) {
          return {'cancelled': true, 'reason': 'permission_unknown'};
        }
        if (!result.granted) {
          showPermissionDialog(context, result.deniedList!);
          return {'cancelled': true, 'reason': 'permission_denied'};
        }

        try {
          // process death/HW 지연 대비 최대 2분 가드. timeout 시 웹은 cancelled로 인지.
          final response = await _imageCubit
              .getImageWithString(
                type: type,
                limit: receiveData.limit,
                returnType: receiveData.returnType,
              )
              .timeout(
                const Duration(minutes: 2),
                onTimeout: () => null,
              );
          if (response == null) {
            return {'cancelled': true, 'reason': 'no_image'};
          }
          return response.toJson();
        } catch (e) {
          BaseLog.debugLog('getImage error: $e');
          return {'cancelled': true, 'reason': 'error', 'message': e.toString()};
        }
      case ReceiveBridgeKey.getLocation:
        final serviceEnabled = await GeoLocatorUtil.isLocationServiceEnabled;
        LocationData locationData = LocationData(lat: '0.0', lng: '0.0');
        if (serviceEnabled) {
          final result = await _permissionCubit.requestPermission([
            PermissionType.location.name,
          ]);
          if (result != null) {
            if (result.granted) {
              final position = await GeoLocatorUtil.getCurrentPosition;
              locationData = LocationData(
                lat: position.latitude.toString(),
                lng: position.longitude.toString(),
              );

              return locationData.toJson();
            } else {
              showPermissionDialog(context, result.deniedList!);
              return null;
            }
          } else {
            return null;
          }
        } else {
          return null;
        }
      case ReceiveBridgeKey.fileDownload:
        final downloadData = DownloadRequestData.fromJson(message.data);
        final confirm = await showConfirmDialog(
          dialog: CommonConfirmDialog(content: suggestFileDownload),
        );
        if (!confirm) {
          return {'confirm': false};
        }

        // bloc stream을 구독해 최종 상태를 await로 받아 웹에 결과 전달.
        final target = downloadData.downloadRequestData(AppConfig.mainUrl);
        final completer = Completer<Map<String, dynamic>>();
        late final StreamSubscription sub;
        sub = _fileDownloadBloc.stream.listen(
          (state) {
            if (state is FileDownloadSuccessState && state.data == target) {
              if (!completer.isCompleted) {
                completer.complete({'confirm': true, 'success': true});
              }
              sub.cancel();
            } else if (state is FileDownloadErrorState && state.data == target) {
              if (!completer.isCompleted) {
                completer.complete({
                  'confirm': true,
                  'success': false,
                  'error': state.error,
                });
              }
              sub.cancel();
            } else if (state is FileDownloadBusyState &&
                state.rejected == target) {
              if (!completer.isCompleted) {
                completer.complete({
                  'confirm': true,
                  'success': false,
                  'error': 'busy',
                });
              }
              sub.cancel();
            }
          },
          // bloc stream에서 예외가 흐를 경우 unhandled 방지 + 웹에 실패로 응답.
          onError: (e) {
            BaseLog.debugLog('fileDownload stream error: $e');
            if (!completer.isCompleted) {
              completer.complete({
                'confirm': true,
                'success': false,
                'error': 'stream_error',
              });
            }
            sub.cancel();
          },
        );
        _fileDownloadBloc.add(FileDownloadStartEvent(data: target));

        return completer.future.timeout(
          const Duration(seconds: 90),
          onTimeout: () {
            sub.cancel();
            return {
              'confirm': true,
              'success': false,
              'error': 'bridge_timeout',
            };
          },
        );
      case ReceiveBridgeKey.putPreference:
        final preferencesData = PreferencesData.fromJson(message.data);
        await _preferencesCubit.putPreferences(
          key: preferencesData.key,
          value: preferencesData.value,
        );
        break;
      case ReceiveBridgeKey.openMap:
        _openMapCubit.requireOpenMap(message.data);
        break;
      case ReceiveBridgeKey.openImageViewer:
        final imageViewerData = ImageViewerData.fromJson(message.data);
        await screenPush(RouterData.imageViewer.path, extra: imageViewerData);
        break;
      case ReceiveBridgeKey.openExternalUrl:
        final linkData = LinkData.fromJson(message.data);
        _openExternalLinkCubit.requireOpenExternalLink(linkData);
        break;
      case ReceiveBridgeKey.createRestoreCredential:
        return await GetIt.I<RestoreCredentialUseCase>().create(
          message.data['requestJson'] as String,
        );
      case ReceiveBridgeKey.getRestoreCredential:
        return await GetIt.I<RestoreCredentialUseCase>().get(
          message.data['requestJson'] as String,
        );
      case ReceiveBridgeKey.clearRestoreCredential:
        return await GetIt.I<RestoreCredentialUseCase>().clear();
      case null:
        BaseLog.debugLog('unknown bridge key: ${message.key}');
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
    // WebView는 실제 페이지 전에 about:blank에서 onLoadStop이 먼저 온다. 웹이 준비된 첫 페이지에서만 초기 처리한다.
    if (!initOnPageFinished && uri?.scheme != 'about') {
      _handleAppLink(AppLinkUtil.initialLink);
      AppLinkUtil.initialLink = null;
      initOnPageFinished = true;
      // 알림 탭으로 앱이 실행됐다면(콜드 스타트) 웹이 준비된 지금 전달한다
      _notificationTapCubit.check();
    }
  }

  @override
  Future<NavigationActionPolicy?> shouldOverrideUrlLoading(
    NavigationAction action,
  ) async {
    final path = action.request.url?.rawValue ?? '';
    BaseLog.debugLog('shouldOverrideUrlLoading: $path');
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
          ) => SubWebDialog(windowId: action.windowId),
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
    _appLinkSub = _appLinkBloc.streamAppLink(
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
            _permissionCubit.openSettings();
          },
        ),
      );

  Future<String> getFcmToken(BuildContext context) async {
    final permissionData = await _permissionCubit.requestPermission([
      PermissionType.notification.name,
    ]);
    if (permissionData?.granted == true) {
      // 웹이 토큰을 직접 요청한 경우(getFcmToken, 로그인): 다시 받아오고 실패하면 알린다.
      final token = await _firebaseCubit.ensureFcmToken(refresh: true);
      if (token.isEmpty && context.mounted) {
        showAlertDialog(dialog: CommonAlertDialog(content: errorToken));
      }
    } else if (permissionData?.deniedList != null) {
      showPermissionDialog(context, permissionData!.deniedList!);
    }

    return AppConfig.token;
  }
}
