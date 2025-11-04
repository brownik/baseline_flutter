import 'package:common_base/cubit/base_cubit_state.dart';
import 'package:common_model/common/preferences/preferences_data.dart';

abstract class PreferencesCubitState extends BaseCubitState {}

class InitialPreferencesState extends PreferencesCubitState {}

class PreferencesPutRequestState extends PreferencesCubitState {}

class PreferencesPutSuccessState extends PreferencesCubitState {}

class PreferencesGetRequestState extends PreferencesCubitState {}

class PreferencesGetSuccessState extends PreferencesCubitState {
  final String key;
  final PreferencesData data;

  PreferencesGetSuccessState({
    required this.key,
    required this.data,
  });

  @override
  List<Object?> get props => [
        key,
        data,
      ];
}

class PreferencesErrorState extends PreferencesCubitState {
  final String error;

  PreferencesErrorState({
    this.error = '',
  });

  @override
  List<Object?> get props => [
        error,
      ];
}
