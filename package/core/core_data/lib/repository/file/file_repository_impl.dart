import 'package:common_model/common/channel/send/channel_send_data.dart';
import 'package:common_model/state/result_state.dart';
import 'package:core_channel/datasource/file/file_channel_data_source.dart';
import 'package:injectable/injectable.dart';

import 'file_repository.dart';

@LazySingleton(as: FileRepository)
class FileRepositoryImpl implements FileRepository {
  final FileChannelDataSource _datasource;

  FileRepositoryImpl(
    this._datasource,
  );

  @override
  Stream<ResultState> fileDownload(ChannelSendData data) =>
      _datasource.fileDownload(data);
}
