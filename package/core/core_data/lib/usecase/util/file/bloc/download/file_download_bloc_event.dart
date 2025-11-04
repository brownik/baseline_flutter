import 'package:common_base/bloc/base_bloc_event.dart';
import 'package:common_model/util/file/download/request/download_request_data.dart';

abstract class FileDownloadBlocEvent extends BaseBlocEvent {}

class FileDownloadUpdateEvent extends FileDownloadBlocEvent {
  final DownloadRequestData? newData;
  final DownloadRequestData? completeData;
  final DownloadRequestData? errorData;

  FileDownloadUpdateEvent({
    this.newData,
    this.completeData,
    this.errorData,
  });

  @override
  List<Object?> get props => [
    newData,
    completeData,
    errorData,
  ];
}

class FileDownloadStartEvent extends FileDownloadBlocEvent {
  final Set<DownloadRequestData> list;

  FileDownloadStartEvent({
    required this.list,
  });

  @override
  List<Object?> get props => [
    list,
  ];
}
