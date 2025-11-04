import 'package:common_model/common/channel/send/channel_send_data.dart';
import 'package:common_model/social/social_type.dart';
import 'package:common_model/state/result_state.dart';
import 'package:injectable/injectable.dart';

import '../../../repository/social/social_repository.dart';

@injectable
class OpenMapUseCase {
  final SocialRepository _repository;

  OpenMapUseCase(
    this._repository,
  );

  Future<ResultState> invoke(
    SocialType type,
    String lat,
    String lng,
  ) async {
    final sendData = ChannelSendData(
      key: 'openMap',
      data: {
        'type': type.name,
        'lat': lat,
        'lng': lng,
      },
    );
    return _repository.openMap(sendData);
  }
}
