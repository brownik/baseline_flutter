import 'package:cupertino_ui/cupertino_ui.dart';

@immutable
class DraggableSheetConfig {
  final double minHeight;
  final double initialHeight;
  final double maxHeight;

  final double closeVelocity;

  const DraggableSheetConfig({
    required this.minHeight,
    required this.initialHeight,
    required this.maxHeight,
    this.closeVelocity = 100,
  }) : assert(minHeight <= initialHeight && initialHeight <= maxHeight);
}
