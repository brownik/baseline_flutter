import 'package:common_base/screen/base_screen.dart';
import 'package:common_model/util/image_viewer/image_viewer_data.dart';
import 'package:common_model/util/file/download/request/download_request_data.dart';
import 'package:common_resource/image/icon_images.dart';
import 'package:common_resource/strings/messages.dart';
import 'package:common_ui/button/common_elevated_button.dart';
import 'package:common_ui/dialog/common_confirm_dialog.dart';
import 'package:common_ui/image/common_image.dart';
import 'package:common_ui/indicator/common_indicator.dart';
import 'package:common_util/common_toast.dart';
import 'package:common_util/etc_util.dart';
import 'package:common_util/app_config.dart';
import 'package:core_data/usecase/util/file/bloc/download/file_download_bloc.dart';
import 'package:core_data/usecase/util/file/bloc/download/file_download_bloc_event.dart';
import 'package:core_data/usecase/util/file/bloc/download/file_download_bloc_state.dart';
import 'package:material_ui/material_ui.dart';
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
    // _fileDownloadBloc은 lazySingleton(앱 전역 단일 인스턴스)이므로 화면에서 close하지 않음.
    // close 시 main_web_screen 등 다른 화면의 다운로드 처리가 막힘.
  }

  @override
  Widget childWidget(BuildContext context) => MultiBlocListener(
    listeners: [
      BlocListener<FileDownloadBloc, FileDownloadBlocState>(
        listener: (_, state) async {
          if (state is FileDownloadSuccessState) {
            CommonToast.makeToast('다운로드가 완료되었습니다.');
          } else if (state is FileDownloadErrorState) {
            CommonToast.makeToast(state.error);
          } else if (state is FileDownloadBusyState) {
            CommonToast.makeToast('이미 다운로드가 진행 중입니다.');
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
                      if (state is ImageViewerSuccessState) {
                        _fileDownloadBloc.add(
                          FileDownloadStartEvent(
                            data: DownloadRequestData(
                              downloadPath:
                                  '${state.items.url}${state.items.uuids[state.position]}',
                              fileName: '마을e척척_$numericTime.png',
                            ).downloadRequestData(AppConfig.mainUrl),
                          ),
                        );
                      }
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
