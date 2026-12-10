// 내부망일 때만 떠 있는 서버 선택 view. side effect는 BlocListener, UI는 BlocBuilder로 분리.
import 'dart:io';

import 'package:common_base/view/base_view.dart';
import 'package:common_model/common/permission/permission_type.dart';
import 'package:common_ui/text/common_text.dart';
import 'package:common_util/app_config.dart';
import 'package:common_util/base_log.dart';
import 'package:common_util/common_toast.dart';
import 'package:core_data/usecase/common/permission/cubit/permission_cubit.dart';
import 'package:core_data/usecase/common/preferences/cubit/preferences_cubit.dart';
import 'package:core_data/usecase/util/network/bloc/network_bloc.dart';
import 'package:core_data/usecase/util/network/bloc/network_bloc_state.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../dropdown/server_dropdown_button.dart';

class ServerView extends BaseView {
  const ServerView({super.key});

  @override
  BaseViewState<ServerView> createState() => _ServerViewState();
}

class _ServerViewState extends BaseViewState<ServerView> {
  late PreferencesCubit _preferencesCubit;
  late PermissionCubit _permissionCubit;

  // reset 흐름 중복 호출 방어. BlocListener가 같은 ResetState로 두 번 호출되는 경우를 차단.
  bool _resetInFlight = false;

  @override
  void initView() {}

  @override
  void bindDependencies() {
    _preferencesCubit = context.read<PreferencesCubit>();
    _permissionCubit = context.read<PermissionCubit>();
  }

  @override
  Widget childWidget(BuildContext context) =>
      BlocConsumer<NetworkBloc, NetworkBlocState>(
        // NetworkCheckState는 내부 처리용이라 UI 빌드 트리거에서 제외.
        buildWhen: (previous, current) => current is! NetworkCheckState,
        listenWhen: (previous, current) => current is! NetworkCheckState,
        listener: (_, state) {
          if (_resetInFlight) return;
          if (state is NetworkResetState) {
            _resetInFlight = true;
            _resetApp(serverName: state.serverName);
          } else if (state is NetworkErrorState) {
            CommonToast.makeToast(state.error);
            if (state.serverName != 'baseServer') {
              _resetInFlight = true;
              _resetApp();
            }
          }
        },
        builder: (_, state) {
          if (state is! NetworkInsideState) return const SizedBox.shrink();
          return Container(
            height: 50,
            decoration: BoxDecoration(
              border: Border.all(color: Colors.blueGrey),
              color: Colors.blueGrey,
            ),
            child: ServerDropdownButton(
              data: AppConfig.serverList.entries
                  .map((e) => (e.key, e.value))
                  .toList(),
              hint: CommonText(
                AppConfig.currentServerName,
                color: Colors.white,
                fontWeight: FontWeight.bold,
                textAlign: TextAlign.center,
              ),
              onChanged: (server) {
                if (server?.$1 != AppConfig.currentServerName) {
                  _resetApp(serverName: server?.$1 ?? 'baseServer');
                }
              },
              dropdownColor: Colors.blueGrey,
            ),
          );
        },
      );

  void _resetApp({String serverName = 'baseServer'}) async {
    if (Platform.isIOS) {
      final result = await _permissionCubit.requestPermission([
        PermissionType.notification.name,
      ]);
      if (result != null) {
        if (result.granted) {
          _putPreferences(serverName);
        } else {
          _resetInFlight = false; // 재시작하지 않으므로 이후 Reset/Error 상태를 다시 처리할 수 있게 한다
          _permissionCubit.openSettings();
        }
      } else {
        _resetInFlight = false;
        _permissionCubit.openSettings();
      }
    } else {
      _putPreferences(serverName);
    }
  }

  void _putPreferences(String serverName) {
    _preferencesCubit.putPreferences<String>(
      key: 'latestServer',
      value: serverName,
      callback: () async {
        // iOS에서 wifi 전환/시스템 알림 등으로 앱이 잠시 .inactive 상태일 수 있다.
        // restart_app(1.8.3) performEngineRestart는 applicationState != .active면
        // silent abort하므로(NSLog만 남김) .active 복귀를 기다린 뒤 호출한다.
        // Android는 lifecycle 변경이 없어 즉시 실행.
        if (Platform.isIOS) {
          await _waitUntilResumed();
        }
        try {
          BaseLog.debugLog('ServerView: restartApp invoke');
          await restartApp;
          BaseLog.debugLog('ServerView: restartApp returned');
        } catch (e, st) {
          _resetInFlight = false;
          BaseLog.debugLog('ServerView: restartApp FAILED: $e\n$st');
        }
      },
    );
  }

  // 최대 5초까지 100ms 간격으로 AppLifecycleState.resumed 또는 binding 상태 확인.
  // observer로 lifecycle 변경 콜백을 받지 못해도 poll로 안전하게 진행.
  Future<void> _waitUntilResumed({
    Duration timeout = const Duration(seconds: 5),
    Duration interval = const Duration(milliseconds: 100),
  }) async {
    final binding = WidgetsBinding.instance;
    final deadline = DateTime.now().add(timeout);
    while (DateTime.now().isBefore(deadline)) {
      final state = binding.lifecycleState;
      if (state == null || state == AppLifecycleState.resumed) return;
      await Future.delayed(interval);
    }
  }
}
