import 'package:common_util/app_link_util.dart';
import 'package:common_util/observer/custom_bloc_observer.dart';
import 'package:core_data/usecase/common/app_link/bloc/app_link_bloc.dart';
import 'package:core_data/usecase/common/permission/cubit/permission_cubit.dart';
import 'package:core_data/usecase/common/preferences/cubit/preferences_cubit.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:baseline/util/router_util.dart';

import 'injection/di.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  configureDependencies();
  Bloc.observer = CustomBlocObserver();
  _init();
  runApp(
    MultiBlocProvider(
      providers: [
        BlocProvider(create: (_) => GetIt.I<AppLinkBloc>()),
        BlocProvider(create: (_) => GetIt.I<PreferencesCubit>()),
        BlocProvider(create: (_) => GetIt.I<PermissionCubit>()),
      ],
      child: MaterialApp.router(routerConfig: RouterUtil.router),
    ),
  );
}

void _init() async {
  AppLinkUtil.initialLink = await AppLinkUtil.getInitialLink;
}
