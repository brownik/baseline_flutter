import 'package:common_base/cubit/base_cubit_state.dart';

abstract class FirebaseCubitState extends BaseCubitState {}

class FirebaseInitialState extends FirebaseCubitState {}

class FirebaseLoadingState extends FirebaseInitialState {}

class FirebaseErrorState extends FirebaseInitialState {
  final String? error;

  FirebaseErrorState({this.error});

  @override
  List<Object?> get props => [error];
}
