import 'package:common_base/view/page/base_page_view.dart';
import 'package:common_ui/image/common_image.dart';
import 'package:material_ui/material_ui.dart';

class ImagePageView extends BasePageView<String> {
  final TransformationController transformationController;

  const ImagePageView({
    super.key,
    required this.transformationController,
    required super.itemList,
    required super.controller,
    required super.scrollDirection,
    required super.onPageChanged,
  });

  @override
  BasePageViewState<String, ImagePageView> createState() =>
      _ImagePageViewState();
}

class _ImagePageViewState extends BasePageViewState<String, ImagePageView> {
  @override
  void bindDependencies() {}

  @override
  Widget itemBuilder(BuildContext context, int index) => InteractiveViewer(
    transformationController: widget.transformationController,
    minScale: 1.0,
    maxScale: 4.0,
    panEnabled: true,
    scaleEnabled: true,
    clipBehavior: Clip.none,
    child: networkImage(url: itemList[index], fit: BoxFit.contain),
  );
}
