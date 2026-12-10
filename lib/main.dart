// 앱 진입점 표준 (baseline 소유). 프로젝트별 차이는 lib/project/project_app.dart로만 표현한다.
import 'package:baseline/project/project_app.dart';
import 'package:common_util/app_link_util.dart';
import 'package:common_util/observer/custom_bloc_observer.dart';
import 'package:core_data/usecase/common/app_link/bloc/app_link_bloc.dart';
import 'package:core_data/usecase/common/permission/cubit/permission_cubit.dart';
import 'package:core_data/usecase/common/preferences/cubit/preferences_cubit.dart';
import 'package:core_data/usecase/firebase/cubit/firebase_cubit.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:baseline/util/router_util.dart';

import 'injection/di.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // configureDependencies()는 Future. await하지 않으면 외부 모듈 등록이 완료되기 전에
  // 아래 BlocProvider.value(GetIt.I<...>()) 즉시 평가가 일어나 'not registered' 에러 발생.
  await configureDependencies();
  Bloc.observer = CustomBlocObserver();
  // await 하지 않으면 콜드 스타트 딥링크 값이 MainWebScreen의 최초 onLoadStop 체크
  // 시점보다 늦게 도착해 조용히 유실될 수 있음(재시도 로직 없음).
  await _init();
  runApp(
    MultiBlocProvider(
      // lazySingleton(AppLinkBloc, PreferencesCubit, PermissionCubit)은 .value 로 주입.
      // root에서만 사용해 사실상 안전하지만, lazySingleton의 close 위험을 코드 차원에서 차단.
      providers: [
        BlocProvider.value(value: GetIt.I<AppLinkBloc>()),
        BlocProvider.value(value: GetIt.I<PreferencesCubit>()),
        BlocProvider.value(value: GetIt.I<PermissionCubit>()),
        BlocProvider(create: (_) => GetIt.I<FirebaseCubit>()),
        ...?projectApp.globalProviders?.call(),
      ],
      child: MaterialApp.router(
        routerConfig: RouterUtil.router,
        builder: projectApp.fixTextScale ? _fixedTextScaleBuilder : null,
      ),
    ),
  );
}

Future<void> _init() async {
  try {
    AppLinkUtil.initialLink = await AppLinkUtil.getInitialLink;
  } catch (_) {
    AppLinkUtil.initialLink = null;
  }
}

Widget _fixedTextScaleBuilder(BuildContext context, Widget? child) =>
    MediaQuery(
      data: MediaQuery.of(
        context,
      ).copyWith(textScaler: const TextScaler.linear(1.0)),
      child: child!,
    );
