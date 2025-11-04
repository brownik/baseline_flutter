import 'package:core_data/repository/external/external_repository.dart';
import 'package:core_network/datasource/external/external_remote_data_source.dart';
import 'package:injectable/injectable.dart';

@LazySingleton(as: ExternalRepository)
class ExternalRepositoryImpl implements ExternalRepository {
  final ExternalRemoteDataSource _remoteDataSource;

  ExternalRepositoryImpl(
    this._remoteDataSource,
  );

  @override
  Future<String> getStoreVersion(String path) =>
      _remoteDataSource.getStoreVersion(path);
}
