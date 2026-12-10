// Google Play Zero-Tap Sign-In 복원(Restore Credentials) 생성·조회·삭제 use case (Android 전용, iOS는 unsupported)
// 결과: {responseJson, reason, message}. reason이 null이면 성공, 그 외 unsupported/no_credential/canceled/error/channel_error
import 'package:common_model/common/channel/send/channel_send_data.dart';
import 'package:common_model/state/result_state.dart';
import 'package:core_data/repository/common/common_repository.dart';
import 'package:injectable/injectable.dart';

@injectable
class RestoreCredentialUseCase {
  final CommonRepository _repository;

  RestoreCredentialUseCase(this._repository);

  /// 로그인 직후: 서버가 만든 생성 옵션(WebAuthn creation options JSON)으로 복원 키를 만든다.
  Future<Map<String, dynamic>> create(String requestJson) =>
      _invoke('createRestoreCredential', requestJson);

  /// 새 기기 첫 실행: 서버가 만든 조회 옵션(authentication options JSON)으로 복원 키 응답을 받는다.
  Future<Map<String, dynamic>> get(String requestJson) =>
      _invoke('getRestoreCredential', requestJson);

  /// 로그아웃/세션 무효화: 복원 키를 지운다.
  Future<Map<String, dynamic>> clear() => _invoke('clearRestoreCredential', null);

  Future<Map<String, dynamic>> _invoke(String key, String? requestJson) async {
    final result = await _repository.restoreCredential(
      ChannelSendData(
        key: key,
        data: requestJson == null ? null : {'requestJson': requestJson},
      ),
    );
    if (result is Success && result.data is Map) {
      final data = Map<String, dynamic>.from(result.data as Map)..remove('classType');
      return data;
    }
    return {'reason': 'channel_error', 'message': result is Error ? '${result.error}' : null};
  }
}
