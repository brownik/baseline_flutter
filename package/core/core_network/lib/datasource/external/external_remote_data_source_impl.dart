import 'package:core_network/datasource/external/external_remote_data_source.dart';
import 'package:core_network/service/external/external_service.dart';
import 'package:injectable/injectable.dart';

@LazySingleton(as: ExternalRemoteDataSource)
class ExternalRemoteDataSourceImpl implements ExternalRemoteDataSource {
  final ExternalService _service;

  ExternalRemoteDataSourceImpl(this._service);

  @override
  Future<String> getStoreVersion(String path) => _service.getStoreVersion(path);
}
