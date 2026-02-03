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
          token = TokenData.fromJson(data).token;
          break;
        case Error(:final error):
          errorMessage = error;
          break;
        default:
          break;
      }
    });

    if (errorMessage != null) {
      FirebaseErrorState(error: errorMessage);
    }

    return token;
  }
}
