import 'dart:io';

import 'package:common_base/view/base_view.dart';
import 'package:common_model/common/permission/permission_type.dart';
import 'package:common_ui/text/common_text.dart';
import 'package:common_util/app_config.dart';
import 'package:common_util/common_toast.dart';
import 'package:core_data/usecase/common/permission/cubit/permission_cubit.dart';
import 'package:core_data/usecase/common/preferences/cubit/preferences_cubit.dart';
import 'package:core_data/usecase/util/network/bloc/network_bloc.dart';
import 'package:core_data/usecase/util/network/bloc/network_bloc_event.dart';
import 'package:core_data/usecase/util/network/bloc/network_bloc_state.dart';
import 'package:flutter/material.dart';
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
  late NetworkBloc _networkBloc;

  @override
  void initView() {}

  @override
  void bindDependencies() {
    _preferencesCubit = context.read<PreferencesCubit>();
    _permissionCubit = context.read<PermissionCubit>();
    _networkBloc = context.read<NetworkBloc>();
  }

  @override
  Widget childWidget(BuildContext context) =>
      BlocBuilder<NetworkBloc, NetworkBlocState>(
        buildWhen: (previous, current) => current != NetworkCheckState,
        builder: (_, state) {
          Widget view = SizedBox.shrink();
          if (state is NetworkCheckState) {
            _networkBloc.add(
              NetworkCheckEvent(
                serverName: state.serverName,
                networkData: state.networkData,
              ),
            );
          } else if (state is NetworkInsideState) {
            view = Container(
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
            // _networkBloc.add(NetworkRemoveEvent());
          } else if (state is NetworkOutsideState) {
            // _networkBloc.add(NetworkRemoveEvent());
          } else if (state is NetworkResetState) {
            _resetApp(serverName: state.serverName);
          } else if (state is NetworkErrorState) {
            CommonToast.makeToast(state.error);
            if (state.serverName != 'baseServer') {
              _resetApp();
            }
          }
          return view;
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
          _permissionCubit.openSettings();
        }
      } else {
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
      callback: () {
        restartApp;
      },
    );
  }
}
