import 'package:common_base/bloc/base_bloc_event.dart';

abstract class AppLinkBlocEvent extends BaseBlocEvent {
  const AppLinkBlocEvent();
}

class AppLinkListenEvent extends AppLinkBlocEvent {
  final Uri? uri;
  final dynamic error;
  final bool isDone;

  AppLinkListenEvent({
    this.uri,
    this.error,
    this.isDone = false,
  });

  @override
  List<Object?> get props => [
        uri,
        error,
        isDone,
      ];
}
