import 'package:common_base/cubit/base_cubit.dart';
import 'package:common_model/common/link/link_data.dart';
import 'package:common_model/state/result_state.dart';
import 'package:core_data/usecase/common/external_link/cubit/open_external_link_cubit_state.dart';
import 'package:core_data/usecase/common/external_link/open_external_link_use_case.dart';
import 'package:injectable/injectable.dart';

@injectable
class OpenExternalLinkCubit extends BaseCubit<OpenExternalLinkCubitState> {
  final OpenExternalLinkUseCase _openExternalLinkUseCase;

  OpenExternalLinkCubit(this._openExternalLinkUseCase)
    : super(OpenExternalLinkInitialState());

  Future<bool> requireOpenExternalLink(LinkData data) async {
    emit(TryOpenExternalLinkState());
    final result = await _openExternalLinkUseCase.invoke(data);
    if (result is Success) {
      emit(OpenExternalLinkSuccessState());
    } else if (result is Error) {
      emit(OpenExternalLinkErrorState(error: result.error));
    }
    return result is Success;
  }
}
