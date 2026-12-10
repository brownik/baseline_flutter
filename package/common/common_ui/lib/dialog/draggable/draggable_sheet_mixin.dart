import 'package:common_base/view/base_view.dart';
import 'package:material_ui/material_ui.dart';
import 'draggable_sheet_config.dart';

mixin DraggableSheetMixin<T extends BaseView>
    on BaseViewState<T>, TickerProvider {
  late AnimationController _snapController;
  late DraggableSheetConfig config;

  final ValueNotifier<double> sheetHeight = ValueNotifier(0);

  void initDraggableSheet(DraggableSheetConfig config) {
    this.config = config;
    sheetHeight.value = config.initialHeight;

    _snapController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 300),
    );
  }

  void disposeDraggableSheet() {
    _snapController.dispose();
  }

  void handleDragUpdate(DragUpdateDetails details, BuildContext context) {
    final screenHeight = MediaQuery.of(context).size.height;
    final delta = details.primaryDelta ?? 0;

    double newHeight = sheetHeight.value - (delta / screenHeight);

    newHeight = _applyRubberBand(newHeight, config.minHeight, config.maxHeight);

    sheetHeight.value = newHeight;
  }

  double _applyRubberBand(double value, double min, double max) {
    const resistance = 0.35;

    if (value < min) {
      return min - (min - value) * resistance;
    }
    if (value > max) {
      return max + (value - max) * resistance;
    }
    return value;
  }

  bool handleDragEnd(DragEndDetails details) {
    final velocity = details.velocity.pixelsPerSecond.dy;
    final current = sheetHeight.value;

    if (current < config.minHeight || velocity > config.closeVelocity) {
      return true;
    }

    if (velocity < -config.closeVelocity) {
      animateTo(config.maxHeight);
      return false;
    }

    animateTo(config.initialHeight);
    return false;
  }

  void animateTo(double target) {
    final animation = Tween<double>(
      begin: sheetHeight.value,
      end: target,
    ).animate(CurvedAnimation(parent: _snapController, curve: Curves.easeOut));

    animation.addListener(() {
      sheetHeight.value = animation.value;
    });

    _snapController
      ..reset()
      ..forward();
  }
}
