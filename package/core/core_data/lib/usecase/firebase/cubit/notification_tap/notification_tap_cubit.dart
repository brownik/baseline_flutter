// 푸시 알림 탭 데이터를 받아 화면(웹 브리지)에 전달하는 Cubit. 앱 전역 하나(lazySingleton)
import 'dart:async';

import 'package:common_base/cubit/base_cubit.dart';
import 'package:injectable/injectable.dart';

import '../../get_notification_tap_use_case.dart';
import 'notification_tap_cubit_state.dart';

@lazySingleton
class NotificationTapCubit extends BaseCubit<NotificationTapCubitState> {
  final GetNotificationTapUseCase _useCase;
  StreamSubscription<void>? _signalSub;

  NotificationTapCubit(this._useCase) : super(NotificationTapInitialState()) {
    // 앱 실행 중 탭: native 신호를 받으면 데이터를 가져온다
    _signalSub = _useCase.signals.listen((_) => check());
  }

  /// 보관된 탭 데이터가 있으면 전달한다. 콜드 스타트(알림으로 앱 실행)는 웹이 준비된 뒤 호출한다.
  Future<void> check() async {
    final data = await _useCase.invoke();
    if (data != null && data.isNotEmpty && !isClosed) {
      emit(NotificationTapReceivedState(data: data, receivedAt: DateTime.now()));
    }
  }

  @override
  Future<void> close() {
    _signalSub?.cancel();
    return super.close();
  }
}
