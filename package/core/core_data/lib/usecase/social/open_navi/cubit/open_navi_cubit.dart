// 길안내 앱 열기 Cubit
import 'package:common_base/cubit/base_cubit.dart';
import 'package:common_model/state/result_state.dart';
import 'package:injectable/injectable.dart';

import '../open_navi_use_case.dart';
import 'open_navi_cubit_state.dart';

@injectable
class OpenNaviCubit extends BaseCubit<OpenNaviCubitState> {
  final OpenNaviUseCase _openNaviUseCase;

  OpenNaviCubit(this._openNaviUseCase) : super(OpenNaviInitialState());

  Future<void> requireOpenNavi(Map<String, dynamic> data) async {
    emit(TryOpenNaviState());
    final result = await _openNaviUseCase.invoke(data);
    if (result is Success) {
      emit(OpenNaviSuccessState());
    } else if (result is Error) {
      emit(OpenNaviErrorState(error: result.error ?? ''));
    }
  }
}
