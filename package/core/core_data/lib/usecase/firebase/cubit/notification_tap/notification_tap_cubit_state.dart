// 알림 탭 데이터 상태
import 'package:common_base/cubit/base_cubit_state.dart';

abstract class NotificationTapCubitState extends BaseCubitState {}

class NotificationTapInitialState extends NotificationTapCubitState {}

class NotificationTapReceivedState extends NotificationTapCubitState {
  final Map<String, dynamic> data;

  // 같은 데이터가 연속으로 와도 다시 전달되도록 수신 시각을 함께 비교한다.
  final DateTime receivedAt;

  NotificationTapReceivedState({required this.data, required this.receivedAt});

  @override
  List<Object?> get props => [data, receivedAt];
}
