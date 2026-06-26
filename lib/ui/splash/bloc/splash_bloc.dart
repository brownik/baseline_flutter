import 'dart:async';
import 'dart:io';

import 'package:common_base/bloc/base_bloc.dart';
import 'package:common_model/common/package/package_info_data.dart';
import 'package:common_model/common/permission/result/result_permission_data.dart';
import 'package:common_model/common/preferences/preferences_data.dart';
import 'package:common_model/firebase/token/token_data.dart';
import 'package:common_model/state/result_state.dart';
import 'package:common_resource/strings/urls.dart';
import 'package:common_util/app_config.dart';
import 'package:core_data/usecase/common/get_package_info_use_case.dart';
import 'package:core_data/usecase/common/permission/open_settings_use_case.dart';
import 'package:core_data/usecase/common/permission/request_permission_use_case.dart';
import 'package:core_data/usecase/common/preferences/get_preferences_use_case.dart';
import 'package:core_data/usecase/common/preferences/put_preferences_use_case.dart';
import 'package:core_data/usecase/external/get_store_version_use_case.dart';
import 'package:core_data/usecase/firebase/get_remote_config_use_case.dart';
import 'package:core_data/usecase/firebase/get_token_use_case.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';
import 'package:maeul_e/ui/splash/bloc/splash_bloc_event.dart';
import 'package:maeul_e/ui/splash/bloc/splash_bloc_state.dart';

@lazySingleton
class SplashBloc extends BaseBloc<SplashBlocEvent, SplashBlocState> {
  final GetPackageInfoUseCase _getPackageInfoUseCase;
  final PutPreferencesUseCase _putPreferencesUseCase;
  final GetPreferencesUseCase _getPreferencesUseCase;
  final GetStoreVersionUseCase _getStoreVersionUseCase;
  final GetTokenUseCase _getTokenUseCase;
  final RequestPermissionUseCase _requestPermissionUseCase;
  final OpenSettingsUseCase _openSettingsUseCase;
  final GetRemoteConfigUseCase _getRemoteConfigUseCase;

  SplashBloc(
    this._getPackageInfoUseCase,
    this._putPreferencesUseCase,
    this._getPreferencesUseCase,
    this._getStoreVersionUseCase,
    this._getTokenUseCase,
    this._requestPermissionUseCase,
    this._openSettingsUseCase,
    this._getRemoteConfigUseCase,
  ) : super(SplashInitialState()) {
    on<SplashGetPackageInfoEvent>(_getPackageInfoEvent);
    on<SplashGetServerInfoEvent>(_getServerInfoEvent);
    on<SplashCheckUpdateEvent>(_checkUpdateEvent);
    on<SplashCheckNotificationPermissionEvent>(
      _checkNotificationPermissionEvent,
    );
    on<SplashOpenSettingsEvent>(_openSettingsEvent);
    on<SplashGetTokenEvent>(_getTokenEvent);
    on<SplashCompleteInitialEvent>(_completeInitialEvent);
  }

  Future<void> _getPackageInfoEvent(
    SplashGetPackageInfoEvent event,
    Emitter<SplashBlocState> emit,
  ) async {
    emit(SplashGetPackageInfoState());
    final result = await _getPackageInfoUseCase.invoke().then((result) {
      if (result is Success) {
        return SplashSuccessPackageInfoState(
          packageInfo: PackageInfoData.fromJson(result.data!),
        );
      } else {
        return SplashErrorPackageInfoState();
      }
    });
    emit(result);
  }

  Future<void> _getServerInfoEvent(
    SplashGetServerInfoEvent event,
    Emitter<SplashBlocState> emit,
  ) async {
    emit(SplashGetServerInfoState());
    String serverName = 'baseServer';
    final lastServer = await _getPreferencesUseCase.invoke(
      'latestServer',
      serverName,
    );
    if (lastServer is Success) {
      serverName = PreferencesData.fromJson(lastServer.data!).value;
    }
    final servers = await _getRemoteConfigUseCase.invoke('serverList');
    Map<String, String> serverList = AppConfig.serverList;
    try {
      if (servers is Success) {
        servers.data!.map((key, value) {
          if (key == 'baseServer') {
            serverList[key] = value.toString();
          } else {
            (value as Map<String, String>).forEach((devKey, devValue) {
              serverList[devKey] = devValue.toString();
            });
          }
        });
        serverList.remove('classType');
      }
    } catch (e) {}
    emit(
      SplashCompleteGetServerInfoState(
        serverName: serverName,
        serverList: serverList,
      ),
    );
  }

  Future<void> _checkUpdateEvent(
    SplashCheckUpdateEvent event,
    Emitter<SplashBlocState> emit,
  ) async {
    emit(SplashCheckUpdateState());
    emit(await _checkUpdate());
  }

  void _checkNotificationPermissionEvent(
    SplashCheckNotificationPermissionEvent event,
    Emitter<SplashBlocState> emit,
  ) async {
    emit(SplashCheckNotificationPermissionState());
    String check = 'n';
    await _getPreferencesUseCase.invoke('checkNotification', 'n').then((
      result,
    ) {
      if (result is Success) {
        check = PreferencesData.fromJson(result.data!).value;
      }
    });
    final result = await _requestPermissionUseCase
        .invoke(event.types.map((type) => type.name).toList())
        .then(
          (result) => switch (result) {
            Success<ResultPermissionData>(:final data) =>
              SplashSuccessNotificationPermissionState(),
            Error<ResultPermissionData>(:final error) =>
              SplashErrorNotificationPermissionState(error: result.error),
            _ => SplashErrorNotificationPermissionState(),
          },
        );
    emit(result);
  }

  Future<void> _openSettingsEvent(
    SplashOpenSettingsEvent event,
    Emitter<SplashBlocState> emit,
  ) async {
    emit(SplashOpenSettingsState());
    await _openSettingsUseCase.invoke();
  }

  Future<void> _getTokenEvent(
    SplashGetTokenEvent event,
    Emitter<SplashBlocState> emit,
  ) async {
    emit(SplashGetTokenState());
    emit(await getFcmToken());
  }

  Future<SplashBlocState> _checkUpdate() async {
    String path = '';
    if (Platform.isAndroid) {
      path =
          'https://play.google.com/store/apps/details?id=$androidBundleId&gl=US';
    } else if (Platform.isIOS) {
      path = Uri.https('itunes.apple.com', '/lookup', {
        'bundleId': iOSBundleId,
        'country': 'kr',
      }).toString();
    }
    final appVersion = AppConfig.packageInfo.versionName;
    if (appVersion.isNotEmpty) {
      final update = await _getStoreVersionUseCase.invoke(appVersion, path);
      return SplashCheckedUpdateState(update: update);
    } else {
      return SplashCheckedUpdateState(update: false);
    }
  }

  Future<SplashBlocState> getFcmToken() async {
    // native가 reply를 누락(iOS APNs 미등록 nil-nil 등)하면 Future가 영원히 pending되는 것을 차단.
    try {
      final state = await _getTokenUseCase.invoke().timeout(
            const Duration(seconds: 15),
          );
      if (state is Success) {
        final data = TokenData.fromJson(state.data!);
        return SplashSuccessTokenState(token: data.token);
      } else if (state is Error) {
        return SplashErrorTokenState(error: state.error);
      } else {
        return SplashErrorTokenState();
      }
    } on TimeoutException {
      return SplashErrorTokenState(error: 'token_timeout');
    } catch (e) {
      return SplashErrorTokenState(error: e.toString());
    }
  }

  void _completeInitialEvent(
    SplashCompleteInitialEvent event,
    Emitter<SplashBlocState> emit,
  ) {
    emit(SplashCompleteInitialState());
  }
}
