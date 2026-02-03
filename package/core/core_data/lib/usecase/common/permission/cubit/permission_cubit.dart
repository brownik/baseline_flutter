import 'package:common_base/cubit/base_cubit.dart';
import 'package:common_model/common/permission/result/result_permission_data.dart';
import 'package:common_model/state/result_state.dart';
import 'package:common_resource/strings/messages.dart';
import 'package:common_util/extension/iterable_extension.dart';
import 'package:core_data/usecase/common/permission/cubit/permission_cubit_state.dart';
import 'package:injectable/injectable.dart';

import '../open_settings_use_case.dart';
import '../request_permission_use_case.dart';

@lazySingleton
class PermissionCubit extends BaseCubit<PermissionCubitState> {
  final RequestPermissionUseCase _requestPermissionUseCase;
  final OpenSettingsUseCase _openSettingsUseCase;

  PermissionCubit(this._requestPermissionUseCase, this._openSettingsUseCase)
    : super(PermissionInitialState());

  Future<ResultPermissionData?> requestPermission(
    List<String> permissionNames,
  ) async {
    emit(PermissionRequestState());
    final result = await _requestPermissionUseCase
        .invoke(permissionNames)
        .then(
          (result) => switch (result) {
            Success<ResultPermissionData>(:final data) =>
              data.granted
                  ? PermissionGrantedState(
                      resultData: ResultPermissionData(granted: true),
                    )
                  : (data.deniedList.isNotNullOrEmpty
                        ? PermissionDeniedState(
                            resultData: ResultPermissionData(
                              granted: false,
                              deniedList: data.deniedList,
                            ),
                          )
                        : PermissionErrorState(error: errorPermissionResult)),
            Error<ResultPermissionData>(:final error) => PermissionErrorState(
              error: error,
            ),
            _ => PermissionErrorState(error: commonError),
          },
        );
    emit(result);
    return result.resultData;
  }

  Future<void> openSettings() async {
    emit(OpenSettingsState());
    await _openSettingsUseCase.invoke();
    emit(PermissionInitialState());
  }
}
