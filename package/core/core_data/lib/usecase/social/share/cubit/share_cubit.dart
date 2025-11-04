import 'package:common_base/cubit/base_cubit.dart';
import 'package:common_model/social/kakao/share/template/kakao_share_template_data.dart';
import 'package:common_model/social/social_type.dart';
import 'package:common_model/state/result_state.dart';
import 'package:core_data/usecase/social/share/cubit/share_cubit_state.dart';
import 'package:injectable/injectable.dart';

import '../share_use_case.dart';

@lazySingleton
class ShareCubit extends BaseCubit<ShareCubitState> {
  final ShareUseCase _shareUseCase;

  ShareCubit(
    this._shareUseCase,
  ) : super(ShareInitialState());

  Future<void> requireShare(
    SocialType type,
    KakaoShareTemplateData data,
  ) async {
    emit(TryShareState());
    final result = await _shareUseCase.invoke(data);
    if (result is Success) {
      emit(ShareSuccessState());
    } else if (result is Error) {
      emit(ShareErrorState(error: result.error));
    }
  }
}
