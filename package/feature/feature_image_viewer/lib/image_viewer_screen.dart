import 'package:common_base/screen/base_screen.dart';
import 'package:common_model/util/image_viewer/image_viewer_data.dart';
import 'package:common_model/util/file/download/request/download_request_data.dart';
import 'package:common_resource/image/icon_images.dart';
import 'package:common_resource/strings/messages.dart';
import 'package:common_ui/button/common_elevated_button.dart';
import 'package:common_ui/dialog/common_confirm_dialog.dart';
import 'package:common_ui/image/common_image.dart';
import 'package:common_ui/indicator/common_indicator.dart';
import 'package:common_util/etc_util.dart';
import 'package:common_util/app_config.dart';
import 'package:core_data/usecase/util/file/bloc/download/file_download_bloc.dart';
import 'package:core_data/usecase/util/file/bloc/download/file_download_bloc_event.dart';
import 'package:core_data/usecase/util/file/bloc/download/file_download_bloc_state.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'cubit/image_viewer_cubit.dart';
import 'cubit/image_viewer_cubit_state.dart';
import 'image_page_view.dart';

class ImageViewerScreen extends BaseScreen {
  const ImageViewerScreen({super.key});

  @override
  BaseScreenState<ImageViewerScreen> createState() => _ImageViewerScreenState();
}

class _ImageViewerScreenState extends BaseScreenState<ImageViewerScreen> {
  @override
  bool get backPressEnable => true;

  @override
  Color get backgroundColor => Colors.black;

  late FileDownloadBloc _fileDownloadBloc;
  late ImageViewerCubit _imageViewerCubit;
  final _transformationController = TransformationController();
  PageController? _controller;

  @override
  void initScreen() {}

  @override
  void bindDependencies() {
    _fileDownloadBloc = context.read<FileDownloadBloc>();
    _imageViewerCubit = context.read<ImageViewerCubit>();
  }

  @override
  void disposeScreen() {
    _imageViewerCubit.dispose();
    _fileDownloadBloc.dispose();
  }

  @override
  Widget childWidget(BuildContext context) => MultiBlocListener(
    listeners: [
      BlocListener<FileDownloadBloc, FileDownloadBlocState>(
        listener: (_, state) async {
          if (state is FileDownloadWaitState) {
            if (state.completeData != null) {
              _fileDownloadBloc.add(
                FileDownloadUpdateEvent(completeData: state.completeData!),
              );
            } else if (state.list.isNotEmpty) {
              _fileDownloadBloc.add(FileDownloadStartEvent(list: state.list));
            }
          } else if (state is FileDownloadErrorState) {
            _fileDownloadBloc.add(
              FileDownloadUpdateEvent(errorData: state.errorData),
            );
          }
        },
      ),
    ],
    child: Column(
      children: [
        Align(
          alignment: Alignment.topLeft,
          child: CommonElevatedButton(
            buttonStyle: ElevatedButton.styleFrom(
              backgroundColor: Colors.black,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.zero),
            ),
            child: SizedBox(
              height: 20,
              width: 20,
              child: IconImages.getIconImage(IconImages.btnBackWhite),
            ),
            onPressed: () {
              screenPop(null);
            },
          ),
        ),
        Expanded(
          child: BlocBuilder<ImageViewerCubit, ImageViewerCubitState>(
            builder: (_, state) => switch (state) {
              ImageViewerSuccessState() => _imagePageView(
                state.items,
                state.position,
              ),
              _ => errorImage(),
            },
          ),
        ),
        BlocBuilder<ImageViewerCubit, ImageViewerCubitState>(
          builder: (_, state) => SizedBox(
            height: 80,
            child: switch (state) {
              ImageViewerSuccessState() => roundedIndicator(
                count: state.items.uuids.length,
                position: state.position,
              ),
              _ => SizedBox.shrink(),
            },
          ),
        ),
        Align(
          alignment: Alignment.bottomCenter,
          child: BlocBuilder<ImageViewerCubit, ImageViewerCubitState>(
            builder: (_, state) => CommonElevatedButton(
              buttonStyle: ElevatedButton.styleFrom(
                backgroundColor: Colors.black,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.zero),
              ),
              child: Container(
                height: 60,
                width: 60,
                margin: EdgeInsets.only(bottom: 16),
                child: state is ImageViewerSuccessState
                    ? IconImages.getIconImage(IconImages.btnDownload)
                    : null,
              ),
              onPressed: () {
                showAlertDialog(
                  dialog: CommonConfirmDialog(
                    titleText: alarm,
                    content: suggestFileDownload,
                    leftButtonText: cancel,
                    rightButtonAction: () {
                      state is ImageViewerSuccessState
                          ? _fileDownloadBloc.add(
                              FileDownloadUpdateEvent(
                                newData: DownloadRequestData(
                                  downloadPath:
                                      '${state.items.url}${state.items.uuids[state.position]}',
                                  fileName: '마을e척척_$numericTime.png',
                                ).downloadRequestData(AppConfig.mainUrl),
                              ),
                            )
                          : null;
                    },
                  ),
                );
              },
            ),
          ),
        ),
      ],
    ),
  );

  Widget _imagePageView(ImageViewerData items, int position) {
    _controller ??= PageController(initialPage: items.index);
    return ImagePageView(
      transformationController: _transformationController,
      itemList: items.uuids
          .map((e) => '${AppConfig.mainUrl}${items.url}$e')
          .toList(),
      controller: _controller!,
      scrollDirection: Axis.horizontal,
      onPageChanged: (position) {
        _transformationController.value = Matrix4.identity();
        _imageViewerCubit.setPosition(position);
      },
    );
  }
}
