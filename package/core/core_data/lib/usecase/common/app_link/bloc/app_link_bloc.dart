import 'dart:async';

import 'package:common_base/bloc/base_bloc.dart';
import 'package:common_util/app_link_util.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

import 'app_link_bloc_event.dart';
import 'app_link_bloc_state.dart';

@lazySingleton
class AppLinkBloc extends BaseBloc<AppLinkBlocEvent, AppLinkBlocState> {
  AppLinkBloc() : super(AppLinkInitialState()) {
    on<AppLinkListenEvent>(_streamUriLinkEvent);
  }

  void _streamUriLinkEvent(
    AppLinkListenEvent event,
    Emitter<AppLinkBlocState> emit,
  ) {
    if (event.isDone == true) {
      emit(AppLinkDoneState());
    } else if (event.uri != null) {
      emit(AppLinkSuccessState(uri: event.uri!));
    } else if (event.error != null) {
      emit(AppLinkErrorState(error: event.error));
    }
    emit(AppLinkWaitState());
  }

  Future<Uri?> get getInitialLink => AppLinkUtil.getInitialLink;

  StreamSubscription<Uri> streamAppLink({
    required Function(Uri) listen,
    Function(dynamic)? onError,
    bool cancelOnError = false,
    Function()? onDone,
  }) =>
      AppLinkUtil.streamAppLink(
        listen: listen,
        onError: onError,
        cancelOnError: cancelOnError,
        onDone: onDone,
      );
}
