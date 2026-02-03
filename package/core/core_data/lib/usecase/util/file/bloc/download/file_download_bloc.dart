import 'dart:async';

import 'package:common_base/bloc/base_bloc.dart';
import 'package:common_model/state/result_state.dart';
import 'package:common_util/extension/iterable_extension.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

import '../../file_download_use_case.dart';
import 'file_download_bloc_event.dart';
import 'file_download_bloc_state.dart';

@lazySingleton
class FileDownloadBloc
    extends BaseBloc<FileDownloadBlocEvent, FileDownloadBlocState> {
  final FileDownloadUseCase _fileDownloadUseCase;

  FileDownloadBloc(this._fileDownloadUseCase)
    : super(FileDownloadWaitState(list: {})) {
    on<FileDownloadUpdateEvent>(_updateFileDownloadEvent);
    on<FileDownloadStartEvent>(_startFileDownloadEvent);
  }

  final downloadCompleter = Completer<FileDownloadBlocState>();
  StreamSubscription<ResultState>? _downloader = null;

  void _updateFileDownloadEvent(
    FileDownloadUpdateEvent event,
    Emitter<FileDownloadBlocState> emit,
  ) {
    final list = state.list.copy;
    if (event.completeData != null || event.errorData != null) {
      list.remove(event.completeData);
      list.remove(event.errorData);
      _downloader?.cancel();
      _downloader = null;
    } else if (event.newData != null) {
      list.add(event.newData!);
    }
    emit(FileDownloadWaitState(list: list));
  }

  void _startFileDownloadEvent(
    FileDownloadStartEvent event,
    Emitter<FileDownloadBlocState> emit,
  ) async {
    if (_downloader == null) {
      final stream = _fileDownloadUseCase.invoke(event.list);

      await for (final result in stream) {
        _downloader?.cancel();

        switch (result) {
          case Success():
            emit(
              FileDownloadWaitState(
                list: state.list,
                completeData: state.list.first,
              ),
            );
            break;
          case Error():
            emit(
              FileDownloadErrorState(
                list: state.list,
                errorData: state.list.first,
                error: result.error,
              ),
            );
            break;
          default:
            emit(FileDownloadWaitState(list: state.list));
            break;
        }

        break;
      }
    }
  }
}
