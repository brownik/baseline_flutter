import 'dart:ui';

import 'package:common_base/cubit/base_cubit.dart';
import 'package:common_model/common/preferences/preferences_data.dart';
import 'package:common_model/state/result_state.dart';
import 'package:common_util/app_config.dart';
import 'package:core_data/usecase/common/preferences/cubit/preferences_cubit_state.dart';
import 'package:core_data/usecase/common/preferences/get_preferences_use_case.dart';
import 'package:core_data/usecase/common/preferences/put_preferences_use_case.dart';
import 'package:injectable/injectable.dart';

@lazySingleton
class PreferencesCubit extends BaseCubit<PreferencesCubitState> {
  final PutPreferencesUseCase _putPreferencesUseCase;
  final GetPreferencesUseCase _getPreferencesUseCase;

  PreferencesCubit(this._putPreferencesUseCase, this._getPreferencesUseCase)
    : super(InitialPreferencesState());

  Future<void> putPreferences<T>({
    required String key,
    required T value,
    VoidCallback? callback,
  }) async {
    emit(PreferencesPutRequestState());
    final result = await _putPreferencesUseCase
        .invoke<T>(key, value)
        .then((result) {
          if (result is Success) {
            callback?.call();
            return PreferencesPutSuccessState();
          } else {
            return PreferencesErrorState();
          }
        })
        .onError((e, _) {
          return PreferencesErrorState(error: e.toString());
        });
    emit(result);
  }

  Future<void> getPreferences<T>({
    required String key,
    required T defaultValue,
    required Function(PreferencesData) callback,
  }) async {
    emit(PreferencesGetRequestState());
    final result = await _getPreferencesUseCase
        .invoke(key, defaultValue)
        .then((result) {
          if (result is Success) {
            final data = PreferencesData.fromJson(result.data!);
            callback.call(data);
            return PreferencesGetSuccessState(key: key, data: data);
          } else {
            return PreferencesErrorState();
          }
        })
        .onError((e, _) {
          return PreferencesErrorState(error: e.toString());
        });
    emit(result);
  }
}
