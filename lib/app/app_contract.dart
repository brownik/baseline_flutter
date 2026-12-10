// 프로젝트가 baseline 앱 골격(main, router)에 기여하는 값을 정의하는 계약 (baseline 소유)
import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/single_child_widget.dart';

/// main.dart가 읽는 프로젝트 설정. 인스턴스는 lib/project/project_app.dart(프로젝트 소유)에 둔다.
class ProjectApp {
  const ProjectApp({this.fixTextScale = false, this.globalProviders});

  /// true면 시스템 글자 크기 설정을 무시하고 1.0으로 고정한다.
  final bool fixTextScale;

  /// baseline 공통 전역 provider 외에 앱 전체에 추가로 제공할 provider.
  // List<BlocProvider>로 두면 BlocProvider(create: ...)의 타입 인자가 상위 타입으로 추론돼
  // context.read<구체 타입>()이 ProviderNotFound가 된다. MultiBlocProvider와 같은 SingleChildWidget으로 받는다.
  final List<SingleChildWidget> Function()? globalProviders;
}

/// router_util.dart가 읽는 프로젝트 라우트. 인스턴스는 lib/project/project_routes.dart(프로젝트 소유)에 둔다.
class ProjectRoutes {
  const ProjectRoutes({
    required this.splashBuilder,
    required this.mainWebBuilder,
    this.mainWebProviders,
    this.routes = const [],
  });

  /// 앱 시작 화면(splash). provider 구성까지 프로젝트가 정한다.
  final GoRouterWidgetBuilder splashBuilder;

  /// 메인 웹 화면. 브리지 key·handler가 프로젝트마다 다르므로 프로젝트가 만든다.
  /// key는 router가 뒤로가기 처리를 위해 넘기는 값으로 반드시 화면에 전달한다.
  final Widget Function(Key key) mainWebBuilder;

  /// 메인 웹 화면에 baseline 공통 provider 외에 추가로 제공할 provider.
  // List<BlocProvider>로 두면 BlocProvider(create: ...)의 타입 인자가 상위 타입으로 추론돼
  // context.read<구체 타입>()이 ProviderNotFound가 된다. MultiBlocProvider와 같은 SingleChildWidget으로 받는다.
  final List<SingleChildWidget> Function()? mainWebProviders;

  /// 메인 웹 화면과 같은 shell 안에 추가할 프로젝트 화면 라우트.
  final List<RouteBase> routes;
}
