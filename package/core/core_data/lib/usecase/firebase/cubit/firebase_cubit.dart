import 'package:common_base/cubit/base_cubit.dart';
import 'package:common_model/state/result_state.dart';
import 'package:common_model/firebase/token/token_data.dart';
import 'package:common_util/app_config.dart';
import 'package:core_data/usecase/firebase/cubit/firebase_cubit_state.dart';
import 'package:injectable/injectable.dart';

import '../get_token_use_case.dart';

@injectable
class FirebaseCubit extends BaseCubit<FirebaseCubitState> {
  final GetTokenUseCase _getTokenUseCase;

  FirebaseCubit(this._getTokenUseCase) : super(FirebaseInitialState());

  Future<String?> getFcmToken() async {
    String? token;
    String? errorMessage;
    await _getTokenUseCase.invoke().then((state) {
      switch (state) {
        case Success(:final data):
          // native가 data 없이 성공을 보내면 fromJson에서 TypeError가 나므로 null 처리
          token = data == null ? null : TokenData.fromJson(data).token;
          break;
        case Error(:final error):
          errorMessage = error;
          break;
        default:
          break;
      }
    });

    // 주의: 에러 상태를 emit하지 않는 것이 현재 하위 프로젝트들의 동작이다.
    // dobanjang, dongdong_e는 FirebaseErrorState listener가 있어 emit하면 에러 다이얼로그가 새로 뜨게 된다.
    if (errorMessage != null) {
      FirebaseErrorState(error: errorMessage);
    }

    return token;
  }

  /// FCM 토큰을 보장한다. AppConfig.token이 비어 있을 때만(또는 refresh=true면) 다시 받아와 저장한다.
  /// 실패하거나 timeout이면 빈 문자열을 반환한다 (토큰은 푸시 등록에만 쓰여 앱 동작에는 지장 없음).
  Future<String> ensureFcmToken({
    bool refresh = false,
    Duration timeout = const Duration(seconds: 10),
  }) async {
    if (!refresh && AppConfig.token.isNotEmpty) return AppConfig.token;
    final token = await getFcmToken().timeout(timeout, onTimeout: () => null);
    if (token != null && token.isNotEmpty) AppConfig.token = token;
    return AppConfig.token;
  }
}
