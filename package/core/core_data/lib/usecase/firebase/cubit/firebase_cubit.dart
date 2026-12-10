import 'package:common_base/cubit/base_cubit.dart';
import 'package:common_model/state/result_state.dart';
import 'package:common_model/firebase/token/token_data.dart';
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
}
