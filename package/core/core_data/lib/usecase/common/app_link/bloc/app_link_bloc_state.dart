import 'package:common_base/bloc/base_bloc_state.dart';

abstract class AppLinkBlocState extends BaseBlocState {
  AppLinkBlocState();
}

class AppLinkInitialState extends AppLinkBlocState {}

class AppLinkWaitState extends AppLinkBlocState {}

class AppLinkSuccessState extends AppLinkBlocState {
  final Uri uri;

  AppLinkSuccessState({
    required this.uri,
  });

  @override
  List<Object?> get props => [
        uri,
      ];
}

class AppLinkErrorState extends AppLinkBlocState {
  final dynamic error;

  AppLinkErrorState({
    this.error,
  });

  @override
  List<Object?> get props => [
        error,
      ];
}

class AppLinkDoneState extends AppLinkBlocState {
  AppLinkDoneState();
}
