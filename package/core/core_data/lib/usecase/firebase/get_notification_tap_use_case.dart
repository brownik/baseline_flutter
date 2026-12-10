// 사용자가 탭한 푸시 알림의 FCM data를 native에서 가져오는 use case (가져가면 native 보관분은 비워진다)
import 'package:common_model/common/channel/send/channel_send_data.dart';
import 'package:common_model/state/result_state.dart';
import 'package:core_data/repository/firebase/firebase_repository.dart';
import 'package:injectable/injectable.dart';

@injectable
class GetNotificationTapUseCase {
  final FirebaseRepository _repository;

  GetNotificationTapUseCase(this._repository);

  /// 보관된 탭 데이터. 없으면 null.
  Future<Map<String, dynamic>?> invoke() async {
    final result = await _repository.getNotificationTap(
      ChannelSendData(key: 'getNotificationTap'),
    );
    if (result is! Success) return null;
    final data = (result.data as Map?)?['data'];
    return data is Map ? Map<String, dynamic>.from(data) : null;
  }

  /// native가 알림 탭을 알리는 신호 (앱 실행 중 탭)
  Stream<void> get signals => _repository.notificationTapSignals;
}
