import 'package:flutter_bloc/flutter_bloc.dart';

import 'base_bloc_event.dart';
import 'base_bloc_state.dart';

abstract class BaseBloc<T extends BaseBlocEvent, U extends BaseBlocState>
    extends Bloc<T, U> {
  BaseBloc(super.initialState);

  void init() {}

  void dispose() {}
}
