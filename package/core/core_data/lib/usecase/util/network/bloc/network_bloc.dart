// 내부망 감지 → ServerView 표시 정책 bloc.
// 의도: ① 내부망에서만 ServerView 표시 ② 첫 실행 결정 ③ 외부망/wifi 꺼짐 시 listener 해제(stream도 cancel)
//      ④ 내부망 유지 중 wifi 꺼짐 또는 외부 IP로 변경 시 baseServer 로 reset 후 재시작.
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
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

import 'network_bloc_event.dart';
import 'network_bloc_state.dart';

@injectable
class NetworkBloc extends BaseBloc<NetworkBlocEvent, NetworkBlocState> {
  final RegisterNetworkUseCase _registerNetworkUseCase;
  final UnRegisterNetworkUseCase _unRegisterNetworkUseCase;
  final GetRemoteConfigUseCase _getRemoteConfigUseCase;

  // native stream을 직접 listen하는 subscription. 외부망 결정 시 cancel하여 이후 어떤 native event도 안 받게 한다.
  StreamSubscription<ResultState>? _streamSub;
  // emit.forEach 종료 트리거용 controller. 위 sub가 close되면 함께 close.
  StreamController<NetworkBlocState>? _stateController;

  NetworkBloc(
    this._registerNetworkUseCase,
    this._unRegisterNetworkUseCase,
    this._getRemoteConfigUseCase,
  ) : super(NetworkInitialState(serverName: AppConfig.currentServerName)) {
    on<NetworkObserveEvent>(_observeNetworkEvent);
    on<NetworkRemoveEvent>(_removeNetworkEvent);
    on<NetworkCheckEvent>(_checkNetworkEvent);
  }

  Future<void> _observeNetworkEvent(
    NetworkObserveEvent event,
    Emitter<NetworkBlocState> emit,
  ) async {
    await _stopObserving();
    final controller = StreamController<NetworkBlocState>();
    _stateController = controller;
    _streamSub = _registerNetworkUseCase.invoke().listen(
      (result) {
        if (controller.isClosed) return;
        final next = _processStreamResult(result);
        if (next != null && !controller.isClosed) {
          controller.add(next);
        }
      },
      onDone: () {
        if (!controller.isClosed) controller.close();
      },
      onError: (e) {
        BaseLog.debugLog('NetworkBloc observe error: $e');
        if (!controller.isClosed) controller.close();
      },
    );
    await emit.forEach<NetworkBlocState>(
      controller.stream,
      onData: (state) => state,
    );
  }

  NetworkBlocState? _processStreamResult(ResultState result) {
    if (result is! Success) {
      // 결과 없음 → outside + listener 해제. (앱 재시작이 필요한 케이스는 아님)
      add(NetworkRemoveEvent());
      return NetworkOutsideState(serverName: 'baseServer');
    }

    final data = NetworkData.fromJson(result.data!);

    // wifi 꺼짐 케이스.
    if (!data.isWifi) {
      if (state is NetworkInsideState ||
          AppConfig.currentServerName != 'baseServer') {
        // 백그라운드(카카오 로그인 Custom Tab, 카메라 등)에서는 기기가 앱 네트워크를 끊어 wifi 꺼짐으로 들어온다.
        // 이때 재시작하면 로그인 결과 등을 잃으므로 무시한다 (포그라운드 복귀 후 이벤트로 다시 판단).
        if (WidgetsBinding.instance.lifecycleState != AppLifecycleState.resumed) {
          BaseLog.debugLog('NetworkBloc: 백그라운드 wifi 꺼짐 이벤트 무시');
          return null;
        }
        // restart 흐름 진입 → stream도 끊어 추가 native event/RemoteConfig 호출 차단.
        add(NetworkRemoveEvent());
        return NetworkResetState(serverName: 'baseServer');
      }
      // 첫 결정이 외부망 → listener 해제(stream cancel 포함).
      add(NetworkRemoveEvent());
      return NetworkOutsideState(serverName: 'baseServer');
    }

    // wifi 켜짐 → IP 비교는 _checkNetworkEvent로 위임.
    add(NetworkCheckEvent(
      serverName: state.serverName,
      networkData: data,
    ));
    return null;
  }

  Future<void> _removeNetworkEvent(
    NetworkRemoveEvent event,
    Emitter<NetworkBlocState> emit,
  ) async {
    // Flutter stream을 먼저 끊어 더 이상 native event가 들어와도 처리되지 않게 한다.
    await _stopObserving();
    try {
      await _unRegisterNetworkUseCase.invoke();
    } catch (e) {
      BaseLog.debugLog('NetworkBloc._removeNetworkEvent: $e');
    }
  }

  Future<void> _checkNetworkEvent(
    NetworkCheckEvent event,
    Emitter<NetworkBlocState> emit,
  ) async {
    if (isClosed) return;
    final result = await _getRemoteConfigUseCase.invoke('insideNetwork');
    if (isClosed) return;

    NetworkBlocState resultState;
    bool removeListener = false;

    if (result is Success) {
      final remoteConfigData = result.data;
      if (remoteConfigData != null) {
        final insideNetwork = InsideNetworkData.fromJson(remoteConfigData);
        final isInside =
            event.networkData.address?.startsWith(insideNetwork.ip) ?? false;

        if (isInside) {
          resultState = NetworkInsideState(serverName: state.serverName);
        } else if (state is NetworkInsideState ||
            AppConfig.currentServerName != 'baseServer') {
          // restart 진입 → 더 이상 추가 native event/RemoteConfig 호출이 없도록 stream도 차단.
          resultState = NetworkResetState(serverName: 'baseServer');
          removeListener = true;
        } else {
          resultState = NetworkOutsideState(serverName: state.serverName);
          removeListener = true;
        }
      } else {
        resultState = NetworkOutsideState(serverName: state.serverName);
        removeListener = true;
      }
    } else if (result is Error) {
      // RemoteConfig 실패 → 현재 inside 상태였다면 reset, 아니면 외부망으로 처리.
      // 사내망 판단용 조회라 일반 사용자에게 오류 토스트를 띄우지 않는다 (스토어 리뷰 "RemoteConfig 경고창").
      if (state is NetworkInsideState ||
          AppConfig.currentServerName != 'baseServer') {
        resultState = NetworkResetState(serverName: 'baseServer');
      } else {
        BaseLog.debugLog('NetworkBloc insideNetwork 조회 실패: ${result.error}');
        resultState = NetworkOutsideState(serverName: state.serverName);
      }
      removeListener = true;
    } else {
      resultState = NetworkOutsideState(serverName: state.serverName);
      removeListener = true;
    }

    emit(resultState);
    if (removeListener) {
      add(NetworkRemoveEvent());
    }
  }

  Future<void> _stopObserving() async {
    final sub = _streamSub;
    _streamSub = null;
    final controller = _stateController;
    _stateController = null;
    await sub?.cancel();
    if (controller != null && !controller.isClosed) {
      await controller.close();
    }
  }

  // bloc close 시 stream만 정리. native unregister는 NetworkRemoveEvent에서 이미 처리됨.
  // restart 흐름에서 이전 engine이 destroyContext되는 시점에 unRegister await가 reply를 못 받아
  // 15초 hang하는 문제를 차단(사용자 입장에서 앱이 멈춰 보임).
  @override
  Future<void> close() async {
    await _stopObserving();
    return super.close();
  }

  @override
  void dispose() {}
}
