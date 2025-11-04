import 'package:common_base/cubit/base_cubit.dart';
import 'package:feature_web/ui/dialog/web/cubit/sub_web_cubit_state.dart';
import 'package:injectable/injectable.dart';

@injectable
class SubWebCubit extends BaseCubit<SubWebCubitState> {
  SubWebCubit() : super(SubWebLoadState());

  void setLoadProgress(int progress) {
    if (state is SubWebLoadState) {
      emit(SubWebLoadState(progress: progress));
    }
  }

  void onLoadStop() {
    emit(SubWebLoadStopState());
  }
}
