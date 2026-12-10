// 프로젝트 전용 패키지의 DI 모듈 등록 (프로젝트 소유, baseline은 최초 템플릿만 제공하고 이후 갱신하지 않음)
import 'package:get_it/get_it.dart';
import 'package:injectable/injectable.dart';

import 'project_di.config.dart';

// 이 디렉터리만 스캔하므로 lib/의 @injectable 클래스는 baseline initializer가 등록한다.
// 프로젝트 전용 패키지(feature_map 등)의 모듈만 externalPackageModulesBefore에 추가한다.
@InjectableInit(
  initializerName: 'initProject',
  generateForDir: ['lib/project/injection'],
  externalPackageModulesBefore: [
    // 예: ExternalModule(FeatureMapPackageModule),
  ],
)
Future<void> configureProjectDependencies(GetIt getIt) async =>
    await getIt.initProject();
