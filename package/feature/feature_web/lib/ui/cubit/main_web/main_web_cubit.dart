import 'package:common_base/cubit/base_cubit.dart';
import 'package:feature_web/ui/cubit/main_web/main_web_cubit_state.dart';
import 'package:injectable/injectable.dart';

@lazySingleton
class MainWebCubit extends BaseCubit<MainWebCubitState> {
  MainWebCubit() : super(MainWebInitialState());

  void setLoadProgress(int progress) {
    if (state is MainWebInitialState) {
      emit(MainWebInitialState(progress: progress));
    }
  }

  void onLoadStop() {
    emit(MainWebLoadStopState());
  }
}
