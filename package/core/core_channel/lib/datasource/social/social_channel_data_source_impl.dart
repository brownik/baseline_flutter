import 'package:common_model/common/channel/send/channel_send_data.dart';
import 'package:common_model/state/result_state.dart';
import 'package:injectable/injectable.dart';

import '../../service/social_service.dart';
import 'social_channel_data_source.dart';

@Singleton(as: SocialChannelDataSource)
class SocialChannelDataSourceImpl implements SocialChannelDataSource {
  final SocialService _service;

  SocialChannelDataSourceImpl(this._service);

  @override
  Future<ResultState> signIn(ChannelSendData data) => _service.signIn(data);

  @override
  Future<ResultState> signOut(ChannelSendData data) => _service.signOut(data);

  @override
  Future<ResultState> signDelete(ChannelSendData data) =>
      _service.signDelete(data);

  @override
  Future<ResultState> share(ChannelSendData data) => _service.share(data);

  @override
  Future<ResultState> openMap(ChannelSendData data) => _service.openMap(data);

  @override
  Future<ResultState> openNavi(ChannelSendData data) => _service.openNavi(data);
}
