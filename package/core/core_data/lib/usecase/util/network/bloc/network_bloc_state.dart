import 'package:common_base/bloc/base_bloc_state.dart';
import 'package:common_model/util/network/network_data.dart';

abstract class NetworkBlocState extends BaseBlocState {
  final String serverName;

  NetworkBlocState({
    this.serverName = 'baseServer',
  });
}

class NetworkInitialState extends NetworkBlocState {
  NetworkInitialState({
    required super.serverName,
  });

  @override
  List<Object?> get props => [
        serverName,
      ];
}

class NetworkCheckState extends NetworkBlocState {
  final NetworkData networkData;

  NetworkCheckState({
    required super.serverName,
    required this.networkData,
  });

  @override
  List<Object?> get props => [
        serverName,
        networkData,
      ];
}

class NetworkInsideState extends NetworkBlocState {
  NetworkInsideState({
    required super.serverName,
  });

  @override
  List<Object?> get props => [
        serverName,
      ];
}

class NetworkOutsideState extends NetworkBlocState {
  NetworkOutsideState({
    required super.serverName,
  });

  @override
  List<Object?> get props => [
        serverName,
      ];
}

class NetworkResetState extends NetworkBlocState {
  NetworkResetState({
    required super.serverName,
  });

  @override
  List<Object?> get props => [
        serverName,
      ];
}

class NetworkErrorState extends NetworkBlocState {
  final String error;

  NetworkErrorState({
    this.error = '',
  });

  @override
  List<Object?> get props => [
        error,
      ];
}
