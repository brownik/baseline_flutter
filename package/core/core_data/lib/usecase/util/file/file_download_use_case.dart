import 'dart:async';

import 'package:common_model/common/channel/send/channel_send_data.dart';
import 'package:common_model/state/result_state.dart';
import 'package:common_model/util/file/download/request/download_request_data.dart';
import 'package:injectable/injectable.dart';

import '../../../repository/file/file_repository.dart';

@injectable
class FileDownloadUseCase {
  final FileRepository _repository;

  FileDownloadUseCase(
    this._repository,
  );

  Stream<ResultState> invoke(
    Set<DownloadRequestData> data,
  ) {
    final sendData = ChannelSendData(
      key: 'fileDownload',
      data: data.first.toJson(),
    );
    return _repository.fileDownload(sendData);
  }
}
