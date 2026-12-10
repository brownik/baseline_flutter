import 'package:common_base/bloc/base_bloc_event.dart';
import 'package:common_model/common/permission/permission_type.dart';

abstract class SplashBlocEvent extends BaseBlocEvent {}

class SplashGetPackageInfoEvent extends SplashBlocEvent {}

class SplashGetServerInfoEvent extends SplashBlocEvent {}

class SplashCheckUpdateEvent extends SplashBlocEvent {}

class SplashCheckNotificationPermissionEvent extends SplashBlocEvent {
  final List<PermissionType> types;

  SplashCheckNotificationPermissionEvent({
    required this.types,
  });

  @override
  List<Object?> get props => [
    types,
  ];
}

class SplashOpenSettingsEvent extends SplashBlocEvent {}

class SplashGetTokenEvent extends SplashBlocEvent {}

class SplashCompleteInitialEvent extends SplashBlocEvent {}
