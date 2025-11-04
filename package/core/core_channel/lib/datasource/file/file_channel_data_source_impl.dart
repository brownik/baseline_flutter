import 'package:common_model/common/channel/send/channel_send_data.dart';
import 'package:common_model/state/result_state.dart';
import 'package:injectable/injectable.dart';

import '../../service/file_service.dart';
import 'file_channel_data_source.dart';

@Singleton(as: FileChannelDataSource)
class FileChannelDataSourceImpl implements FileChannelDataSource {
  final FileService _service;

  FileChannelDataSourceImpl(this._service);

  @override
  Stream<ResultState> fileDownload(ChannelSendData data) =>
      _service.fileDownload(data);
}
