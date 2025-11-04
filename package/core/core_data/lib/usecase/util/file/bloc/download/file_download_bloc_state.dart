import 'package:common_base/bloc/base_bloc_state.dart';
import 'package:common_model/util/file/download/request/download_request_data.dart';

abstract class FileDownloadBlocState extends BaseBlocState {
  final Set<DownloadRequestData> list;

  FileDownloadBlocState({
    required this.list,
  });

  @override
  List<Object?> get props => [
    list,
  ];
}

class FileDownloadWaitState extends FileDownloadBlocState {
  final DownloadRequestData? completeData;

  FileDownloadWaitState({
    required super.list,
    this.completeData,
  });

  @override
  List<Object?> get props => [
    list,
    completeData,
  ];
}

class FileDownloadErrorState extends FileDownloadBlocState {
  final String error;
  final DownloadRequestData? errorData;

  FileDownloadErrorState({
    required super.list,
    required this.error,
    this.errorData,
  });

  @override
  List<Object?> get props => [
    list,
    error,
    errorData,
  ];
}
