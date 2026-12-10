// 프로젝트별 splash와 화면 라우트 (프로젝트 소유, baseline은 최초 템플릿만 제공하고 이후 갱신하지 않음)
import 'package:baseline/app/app_contract.dart';
import 'package:baseline/project/main_web/main_web_screen.dart';
import 'package:baseline/project/splash/bloc/splash_bloc.dart';
import 'package:baseline/project/splash/splash_screen.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';

final projectRoutes = ProjectRoutes(
  splashBuilder: (_, _) => MultiBlocProvider(
    providers: [BlocProvider(create: (_) => GetIt.I<SplashBloc>())],
    child: SplashScreen(),
  ),
  // 메인 웹 화면 (브리지 key, handler, 웹 계약은 lib/project/main_web에서 프로젝트가 관리)
  mainWebBuilder: (key) => MainWebScreen(key: key),
  // 메인 웹 화면(브리지 handler)이 추가로 쓰는 provider
  mainWebProviders: () => [],
  // 프로젝트 화면 라우트. 경로 상수는 baseline의 RouterData가 아니라 프로젝트 쪽에 둔다.
  routes: [],
);
