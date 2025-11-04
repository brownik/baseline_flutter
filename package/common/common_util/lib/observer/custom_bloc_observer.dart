import 'package:common_util/base_log.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class CustomBlocObserver extends BlocObserver {
  @override
  void onChange(BlocBase bloc, Change change) {
    BaseLog.debugLog(change);
    super.onChange(bloc, change);
  }
}
