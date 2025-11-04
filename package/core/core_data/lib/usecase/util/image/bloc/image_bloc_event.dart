import 'package:common_base/bloc/base_bloc_event.dart';
import 'package:common_util/image_util.dart';

abstract class ImageBlocEvent extends BaseBlocEvent {}

class GetImageEvent extends ImageBlocEvent {
  final String returnType;
  final PickerType type;
  final int limit;

  GetImageEvent({
    required this.returnType,
    required this.type,
    required this.limit,
  });

  @override
  List<Object?> get props => [
        returnType,
        limit,
      ];
}
