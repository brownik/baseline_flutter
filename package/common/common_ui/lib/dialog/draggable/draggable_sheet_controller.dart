import 'package:cupertino_ui/cupertino_ui.dart';

class DraggableSheetController {
  DraggableSheetController({
    required this.minHeight,
    required this.maxHeight,
    required double initialHeight,
  }) : heightNotifier = ValueNotifier(initialHeight);

  final double minHeight;
  final double maxHeight;
  final ValueNotifier<double> heightNotifier;

  void onDragUpdate(DragUpdateDetails details, double screenHeight) {
    double newHeight =
        heightNotifier.value - (details.primaryDelta! / screenHeight);
    heightNotifier.value = newHeight.clamp(minHeight, maxHeight);
  }
}
