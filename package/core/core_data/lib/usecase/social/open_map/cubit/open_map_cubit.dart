import 'package:common_base/cubit/base_cubit.dart';
import 'package:common_model/social/social_type.dart';
import 'package:common_model/state/result_state.dart';
import 'package:injectable/injectable.dart';

import '../open_map_use_case.dart';
import 'open_map_cubit_state.dart';

@injectable
class OpenMapCubit extends BaseCubit<OpenMapCubitState> {
  final OpenMapUseCase _openMapUseCase;

  OpenMapCubit(this._openMapUseCase) : super(OpenMapInitialState());

  Future<void> requireOpenMap(Map<String, dynamic> data) async {
    emit(TryOpenMapState());
    final result = await _openMapUseCase.invoke(data);
    if (result is Success) {
      emit(OpenMapSuccessState());
    } else if (result is Error) {
      emit(OpenMapErrorState(error: result.error));
    }
  }
}
