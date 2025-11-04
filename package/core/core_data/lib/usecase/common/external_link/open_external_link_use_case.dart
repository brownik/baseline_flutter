import 'package:common_model/common/channel/send/channel_send_data.dart';
import 'package:common_model/common/link/link_data.dart';
import 'package:common_model/state/result_state.dart';
import 'package:core_data/repository/common/common_repository.dart';
import 'package:injectable/injectable.dart';

@injectable
class OpenExternalLinkUseCase {
  final CommonRepository _repository;

  OpenExternalLinkUseCase(
    this._repository,
  );

  Future<ResultState> invoke(LinkData data) async {
    final sendData = ChannelSendData(
      key: 'openExternalLink',
      data: data.toJson(),
    );
    return await _repository.openExternalLink(sendData);
  }
}
