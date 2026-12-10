import 'package:material_ui/material_ui.dart';

class CustomDraggableSheet extends StatelessWidget {
  final Widget mapWidget;
  final Widget topHandle;
  final Widget addressWidget;
  final Function(DragUpdateDetails) onDragUpdate;
  final Function(DragEndDetails) onDragEnd;

  const CustomDraggableSheet({
    super.key,
    required this.mapWidget,
    required this.topHandle,
    required this.addressWidget,
    required this.onDragUpdate,
    required this.onDragEnd,
  });

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
      child: Material(
        color: Colors.white,
        child: Column(
          children: [
            GestureDetector(
              onVerticalDragUpdate: onDragUpdate,
              onVerticalDragEnd: onDragEnd,
              behavior: HitTestBehavior.opaque,
              child: topHandle,
            ),
            addressWidget,
            Expanded(child: mapWidget),
          ],
        ),
      ),
    );
  }
}
