// baseline 패키지 모듈과 앱(lib/)의 @injectable 클래스를 등록하고, 이어서 프로젝트 모듈을 등록 (baseline 소유)
import 'package:baseline/project/injection/project_di.dart';
import 'package:core_channel/injection/di.module.dart';
import 'package:core_data/injection/di.module.dart';
import 'package:core_network/injection/di.module.dart';
import 'package:feature_image_viewer/injection/di.module.dart';
import 'package:feature_server/injection/di.module.dart';
import 'package:feature_web/injection/di.module.dart';
import 'package:get_it/get_it.dart';
import 'package:injectable/injectable.dart';
import 'di.config.dart';

final getIt = GetIt.instance;

@InjectableInit(
  externalPackageModulesBefore: [
    ExternalModule(CoreNetworkPackageModule),
    ExternalModule(CoreDataPackageModule),
    ExternalModule(CoreChannelPackageModule),
    ExternalModule(FeatureImageViewerPackageModule),
    ExternalModule(FeatureServerPackageModule),
    ExternalModule(FeatureWebPackageModule),
  ],
)
Future<void> configureDependencies() async {
  await getIt.init();
  await configureProjectDependencies(getIt);
}
