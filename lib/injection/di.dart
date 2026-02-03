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
  includeMicroPackages: true,
  externalPackageModulesBefore: [
    ExternalModule(CoreNetworkPackageModule),
    ExternalModule(CoreDataPackageModule),
    ExternalModule(CoreChannelPackageModule),
    ExternalModule(FeatureImageViewerPackageModule),
    ExternalModule(FeatureServerPackageModule),
    ExternalModule(FeatureWebPackageModule),
  ],
)

Future<GetIt> configureDependencies() async => await getIt.init();
