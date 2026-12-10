// 앱 라우트 골격 표준 (baseline 소유). splash, 메인 웹 추가 provider, 프로젝트 화면은 lib/project/project_routes.dart가 기여한다.
import 'package:common_base/screen/base_screen.dart';
import 'package:common_model/common/router/router_data.dart';
import 'package:common_model/util/image_viewer/image_viewer_data.dart';
import 'package:core_data/usecase/common/external_link/cubit/open_external_link_cubit.dart';
import 'package:core_data/usecase/firebase/cubit/notification_tap/notification_tap_cubit.dart';
import 'package:core_data/usecase/social/open_map/cubit/open_map_cubit.dart';
import 'package:core_data/usecase/social/share/cubit/share_cubit.dart';
import 'package:core_data/usecase/social/sign/cubit/sign_cubit.dart';
import 'package:core_data/usecase/util/file/bloc/download/file_download_bloc.dart';
import 'package:core_data/usecase/util/image/cubit/image_cubit.dart';
import 'package:core_data/usecase/util/network/bloc/network_bloc.dart';
import 'package:core_data/usecase/util/network/bloc/network_bloc_event.dart';
import 'package:baseline/project/project_routes.dart';
import 'package:feature_image_viewer/cubit/image_viewer_cubit.dart';
import 'package:feature_image_viewer/image_viewer_screen.dart';
import 'package:feature_server/ui/view/server_view.dart';
import 'package:feature_web/ui/cubit/main_web/main_web_cubit.dart';
import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:go_router/go_router.dart';

class RouterUtil {
  static final _rootKey = GlobalKey<NavigatorState>();
  static final _containerKey = GlobalKey<NavigatorState>();
  static final _baseScreenKey = GlobalKey<BaseScreenState>();

  static GoRouter router = GoRouter(
    navigatorKey: _rootKey,
    routes: [
      // splash는 프로젝트 소유 (lib/project/project_routes.dart)
      GoRoute(
        path: RouterData.splash.path,
        builder: projectRoutes.splashBuilder,
      ),
      ShellRoute(
        navigatorKey: _containerKey,
        builder: (_, __, child) {
          return PopScope(
            canPop: false,
            onPopInvokedWithResult: (_, __) async {
              await _baseScreenKey.currentState?.onBackPressed();
            },
            child: Stack(
              children: [
                child,
                Positioned(
                  right: 50,
                  top: 0,
                  child: MultiBlocProvider(
                    providers: [
                      BlocProvider(
                        create: (_) =>
                            GetIt.I<NetworkBloc>()..add(NetworkObserveEvent()),
                      ),
                    ],
                    child: ServerView(),
                  ),
                ),
              ],
            ),
          );
        },
        routes: [
          GoRoute(
            path: RouterData.mainWeb.path,
            pageBuilder: (_, __) => CustomTransitionPage(
              child: MultiBlocProvider(
                // lazySingleton(MainWebCubit, FileDownloadBloc, ShareCubit)은 .value 로 주입.
                // BlocProvider(create:) 사용 시 화면 pop에서 인스턴스가 close되어 다른 화면이 영향받음.
                providers: [
                  BlocProvider.value(value: GetIt.I<MainWebCubit>()),
                  BlocProvider(create: (_) => GetIt.I<SignCubit>()),
                  BlocProvider(create: (_) => GetIt.I<ImageCubit>()),
                  BlocProvider.value(value: GetIt.I<FileDownloadBloc>()),
                  BlocProvider(create: (_) => GetIt.I<OpenMapCubit>()),
                  BlocProvider.value(value: GetIt.I<ShareCubit>()),
                  BlocProvider(create: (_) => GetIt.I<OpenExternalLinkCubit>()),
                  BlocProvider.value(value: GetIt.I<NotificationTapCubit>()),
                  ...?projectRoutes.mainWebProviders?.call(),
                ],
                child: projectRoutes.mainWebBuilder(_baseScreenKey),
              ),
              transitionsBuilder: (_, animation, __, child) =>
                  FadeTransition(opacity: animation, child: child),
            ),
          ),
          GoRoute(
            path: RouterData.imageViewer.path,
            pageBuilder: (_, state) {
              final itemList = state.extra as ImageViewerData;
              return CustomTransitionPage(
                child: MultiBlocProvider(
                  providers: [
                    BlocProvider.value(value: GetIt.I<FileDownloadBloc>()),
                    BlocProvider(
                      create: (_) =>
                          GetIt.I<ImageViewerCubit>()..setItemList(itemList),
                    ),
                  ],
                  child: ImageViewerScreen(),
                ),
                transitionsBuilder: (_, animation, __, child) =>
                    FadeTransition(opacity: animation, child: child),
              );
            },
          ),
          ...projectRoutes.routes,
        ],
      ),
    ],
  );
}
