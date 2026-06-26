// 파일 다운로드 Bloc 이벤트 정의. 단일 다운로드 작업 흐름(Start→Complete/Error)을 명시.
import 'package:common_base/bloc/base_bloc_event.dart';
import 'package:common_model/util/file/download/request/download_request_data.dart';

abstract class FileDownloadBlocEvent extends BaseBlocEvent {}

class FileDownloadStartEvent extends FileDownloadBlocEvent {
  final DownloadRequestData data;

  FileDownloadStartEvent({required this.data});

  @override
  List<Object?> get props => [data];
}

class FileDownloadCompleteEvent extends FileDownloadBlocEvent {
  final DownloadRequestData data;

  FileDownloadCompleteEvent({required this.data});

  @override
  List<Object?> get props => [data];
}

class FileDownloadErrorEvent extends FileDownloadBlocEvent {
  final DownloadRequestData data;
  final String error;

  FileDownloadErrorEvent({required this.data, required this.error});

  @override
  List<Object?> get props => [data, error];
}
