// 파일 다운로드 상태 머신 Bloc. 단일 작업 진행 추적 + 타임아웃 가드로 native 콜백 누락에 안전.
import 'dart:async';
import 'dart:io';

import 'package:common_base/bloc/base_bloc.dart';
import 'package:common_model/common/permission/permission_type.dart';
import 'package:common_resource/strings/messages.dart';
import 'package:common_model/state/result_state.dart';
import 'package:common_model/util/file/download/request/download_request_data.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

import '../../../../common/permission/request_permission_use_case.dart';
import '../../file_download_use_case.dart';
import 'file_download_bloc_event.dart';
import 'file_download_bloc_state.dart';

@lazySingleton
class FileDownloadBloc
    extends BaseBloc<FileDownloadBlocEvent, FileDownloadBlocState> {
  final FileDownloadUseCase _useCase;
  final RequestPermissionUseCase _requestPermissionUseCase;

  // native 콜백 누락 방어용 최대 대기 시간.
  static const Duration _downloadTimeout = Duration(seconds: 60);

  StreamSubscription<ResultState>? _activeSub;
  Timer? _timeoutTimer;
  DownloadRequestData? _currentJob;

  FileDownloadBloc(this._useCase, this._requestPermissionUseCase)
    : super(FileDownloadIdleState()) {
    on<FileDownloadStartEvent>(_onStart);
    on<FileDownloadCompleteEvent>(_onComplete);
    on<FileDownloadErrorEvent>(_onError);
  }

  Future<bool> _hasStoragePermission() async {
    final result = await _requestPermissionUseCase.invoke([
      PermissionType.storage.name,
    ]);
    return switch (result) {
      Success(:final data) => data.granted == true,
      _ => false,
    };
  }

  Future<void> _onStart(
    FileDownloadStartEvent event,
    Emitter<FileDownloadBlocState> emit,
  ) async {
    if (_activeSub != null && _currentJob != null) {
      emit(FileDownloadBusyState(current: _currentJob!, rejected: event.data));
      return;
    }

    _currentJob = event.data;
    emit(FileDownloadInProgressState(data: event.data));

    // Android 9 이하는 공용 저장소에 쓰려면 WRITE 권한이 필요하다 (native가 10+에서는 즉시 허용으로 응답).
    if (Platform.isAndroid && !await _hasStoragePermission()) {
      _currentJob = null;
      emit(FileDownloadErrorState(data: event.data, error: cancelPermissionResult));
      emit(FileDownloadIdleState());
      return;
    }

    _activeSub = _useCase.invoke({event.data}).listen(
      (result) {
        switch (result) {
          case Success():
            add(FileDownloadCompleteEvent(data: event.data));
            break;
          case Error():
            add(FileDownloadErrorEvent(
              data: event.data,
              error: (result.error ?? 'download_failed').toString(),
            ));
            break;
          default:
            break;
        }
      },
      onError: (err, _) {
        add(FileDownloadErrorEvent(data: event.data, error: err.toString()));
      },
      onDone: () {
        // native가 success/error 콜백 없이 종료한 경우 방어.
        if (_currentJob == event.data && _activeSub != null) {
          add(FileDownloadErrorEvent(
            data: event.data,
            error: 'download_no_response',
          ));
        }
      },
    );

    _timeoutTimer = Timer(_downloadTimeout, () {
      if (_currentJob == event.data && _activeSub != null) {
        add(FileDownloadErrorEvent(
          data: event.data,
          error: 'download_timeout',
        ));
      }
    });
  }

  void _onComplete(
    FileDownloadCompleteEvent event,
    Emitter<FileDownloadBlocState> emit,
  ) {
    _resetJob();
    emit(FileDownloadSuccessState(data: event.data));
    emit(FileDownloadIdleState());
  }

  void _onError(
    FileDownloadErrorEvent event,
    Emitter<FileDownloadBlocState> emit,
  ) {
    _resetJob();
    emit(FileDownloadErrorState(data: event.data, error: event.error));
    emit(FileDownloadIdleState());
  }

  void _resetJob() {
    _timeoutTimer?.cancel();
    _timeoutTimer = null;
    _activeSub?.cancel();
    _activeSub = null;
    _currentJob = null;
  }

  @override
  Future<void> close() {
    _resetJob();
    return super.close();
  }
}
