import 'dart:async';

import 'package:common_base/bloc/base_bloc.dart';
import 'package:common_model/common/network/inside/inside_network_data.dart';
import 'package:common_model/state/result_state.dart';
import 'package:common_model/util/network/network_data.dart';
import 'package:common_util/app_config.dart';
import 'package:common_util/base_log.dart';
import 'package:core_data/usecase/firebase/get_remote_config_use_case.dart';
import 'package:core_data/usecase/util/network/register_network_use_case.dart';
import 'package:core_data/usecase/util/network/un_register_network_use_case.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

import 'network_bloc_event.dart';
import 'network_bloc_state.dart';

@injectable
class NetworkBloc extends BaseBloc<NetworkBlocEvent, NetworkBlocState> {
  final RegisterNetworkUseCase _registerNetworkUseCase;
  final UnRegisterNetworkUseCase _unRegisterNetworkUseCase;
  final GetRemoteConfigUseCase _getRemoteConfigUseCase;

  NetworkBloc(
    this._registerNetworkUseCase,
    this._unRegisterNetworkUseCase,
    this._getRemoteConfigUseCase,
  ) : super(NetworkInitialState(serverName: AppConfig.currentServerName)) {
    on<NetworkObserveEvent>(_observeNetworkEvent);
    on<NetworkRemoveEvent>(_removeNetworkEvent);
    on<NetworkCheckEvent>(_checkNetworkEvent);
  }

  void _observeNetworkEvent(
    NetworkObserveEvent event,
    Emitter<NetworkBlocState> emit,
  ) async {
    return emit.forEach<ResultState>(
      _registerNetworkUseCase.invoke(),
      onData: (result) {
        if (result is Success) {
          final data = NetworkData.fromJson(result.data!);
          if (data.isWifi) {
            return NetworkCheckState(
              serverName: state.serverName,
              networkData: data,
            );
          } else {
            if (state is NetworkInsideState ||
                AppConfig.currentServerName != 'baseServer') {
              return NetworkResetState(serverName: 'baseServer');
            } else {
              return NetworkOutsideState(serverName: 'baseServer');
            }
          }
        }
        return NetworkOutsideState(serverName: 'baseServer');
      },
    );
  }

  void _removeNetworkEvent(
    NetworkRemoveEvent event,
    Emitter<NetworkBlocState> emit,
  ) async {
    await _unRegisterNetworkUseCase
        .invoke()
        .then((result) {
          switch (result) {
            case Success():
            case Error():
            default:
          }
        })
        .onError((e, s) {
          BaseLog.debugLog('NetworkBloc._removeNetworkEvent: $e');
        });
  }

  Future<void> _checkNetworkEvent(
    NetworkCheckEvent event,
    Emitter<NetworkBlocState> emit,
  ) async {
    final result = await _getRemoteConfigUseCase.invoke('insideNetwork').then((
      result,
    ) {
      NetworkBlocState resultState;
      if (result is Success) {
        final remoteConfigData = result.data;
        if (remoteConfigData != null) {
          final insideNetwork = InsideNetworkData.fromJson(remoteConfigData);
          if (event.networkData.address!.startsWith(insideNetwork.ip)) {
            resultState = NetworkInsideState(serverName: state.serverName);
          } else {
            resultState = NetworkOutsideState(serverName: state.serverName);
          }
        } else {
          resultState = NetworkOutsideState(serverName: state.serverName);
        }
      } else if (result is Error) {
        resultState = NetworkErrorState(error: result.error);
      } else {
        resultState = NetworkOutsideState(serverName: state.serverName);
      }
      return resultState;
    });
    emit(result);
  }

  @override
  void dispose() {}
}
