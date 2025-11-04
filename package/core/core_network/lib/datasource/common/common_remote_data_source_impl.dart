import 'package:common_util/app_config.dart';
import 'package:core_network/service/common/common_service.dart';
import 'package:injectable/injectable.dart';

import 'common_remote_data_source.dart';

@LazySingleton(as: CommonRemoteDataSource)
class CommonRemoteDataSourceImpl implements CommonRemoteDataSource {
  final CommonService _service;

  CommonRemoteDataSourceImpl(this._service);

  String get _baseUrl => AppConfig.mainUrl;
}
