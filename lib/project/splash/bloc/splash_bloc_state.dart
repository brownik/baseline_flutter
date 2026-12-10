import 'package:common_base/bloc/base_bloc_state.dart';
import 'package:common_model/common/package/package_info_data.dart';

abstract class SplashBlocState extends BaseBlocState {}

class SplashInitialState extends SplashBlocState {}

class SplashGetPackageInfoState extends SplashBlocState {}

class SplashSuccessPackageInfoState extends SplashBlocState {
  final PackageInfoData packageInfo;

  SplashSuccessPackageInfoState({
    required this.packageInfo,
  });

  @override
  List<Object?> get props => [
        packageInfo,
      ];
}

class SplashGetServerInfoState extends SplashBlocState {}

class SplashCompleteGetServerInfoState extends SplashBlocState {
  final String serverName;
  final Map<String, String> serverList;

  SplashCompleteGetServerInfoState({
    required this.serverName,
    required this.serverList,
  });

  @override
  List<Object?> get props => [
        serverName,
        serverList,
      ];
}

class SplashErrorPackageInfoState extends SplashBlocState {
  final String error;

  SplashErrorPackageInfoState({
    this.error = '',
  });

  @override
  List<Object?> get props => [
        error,
      ];
}

class SplashOpenSettingsState extends SplashBlocState {}

class SplashCheckUpdateState extends SplashBlocState {}

class SplashCheckedUpdateState extends SplashBlocState {
  final bool update;

  SplashCheckedUpdateState({
    required this.update,
  });

  @override
  List<Object?> get props => [
        update,
      ];
}

class SplashCheckNotificationPermissionState extends SplashBlocState {}

class SplashSuccessNotificationPermissionState extends SplashBlocState {}

class SplashErrorNotificationPermissionState extends SplashBlocState {
  final String? error;

  SplashErrorNotificationPermissionState({
    this.error,
  });

  @override
  List<Object?> get props => [
        error,
      ];
}

class SplashGetTokenState extends SplashBlocState {}

class SplashSuccessTokenState extends SplashBlocState {
  final String token;

  SplashSuccessTokenState({
    required this.token,
  });

  @override
  List<Object?> get props => [
        token,
      ];
}

class SplashErrorTokenState extends SplashBlocState {
  final String? error;

  SplashErrorTokenState({
    this.error,
  });

  @override
  List<Object?> get props => [
        error,
      ];
}

class SplashCompleteInitialState extends SplashBlocState {
  SplashCompleteInitialState();
}
