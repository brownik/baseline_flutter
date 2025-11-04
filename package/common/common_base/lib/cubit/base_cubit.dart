import 'package:flutter_bloc/flutter_bloc.dart';

import 'base_cubit_state.dart';

abstract class BaseCubit<T extends BaseCubitState> extends Cubit<T> {
  BaseCubit(super.initialState);

  void init() {}

  void dispose() {}
}
