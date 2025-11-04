import 'package:common_base/bloc/base_bloc_event.dart';
import 'package:common_model/util/network/network_data.dart';

abstract class NetworkBlocEvent extends BaseBlocEvent {}

class NetworkObserveEvent extends NetworkBlocEvent {}

class NetworkRemoveEvent extends NetworkBlocEvent {}

class NetworkCheckEvent extends NetworkBlocEvent {
  final String serverName;
  final NetworkData networkData;

  NetworkCheckEvent({required this.serverName, required this.networkData});

  @override
  List<Object?> get props => [serverName];
}
