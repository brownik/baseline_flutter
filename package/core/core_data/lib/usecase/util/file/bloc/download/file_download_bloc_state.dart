// 파일 다운로드 Bloc 상태 정의. Idle/InProgress/Success/Error/Busy를 명시적으로 분리.
import 'package:common_base/bloc/base_bloc_state.dart';
import 'package:common_model/util/file/download/request/download_request_data.dart';

abstract class FileDownloadBlocState extends BaseBlocState {}

class FileDownloadIdleState extends FileDownloadBlocState {
  @override
  List<Object?> get props => [];
}

class FileDownloadInProgressState extends FileDownloadBlocState {
  final DownloadRequestData data;

  FileDownloadInProgressState({required this.data});

  @override
  List<Object?> get props => [data];
}

class FileDownloadBusyState extends FileDownloadBlocState {
  final DownloadRequestData current;
  final DownloadRequestData rejected;

  FileDownloadBusyState({required this.current, required this.rejected});

  @override
  List<Object?> get props => [current, rejected];
}

class FileDownloadSuccessState extends FileDownloadBlocState {
  final DownloadRequestData data;

  FileDownloadSuccessState({required this.data});

  @override
  List<Object?> get props => [data];
}

class FileDownloadErrorState extends FileDownloadBlocState {
  final DownloadRequestData data;
  final String error;

  FileDownloadErrorState({required this.data, required this.error});

  @override
  List<Object?> get props => [data, error];
}
