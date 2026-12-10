import 'package:common_model/common/channel/send/channel_send_data.dart';
import 'package:common_model/state/result_state.dart';

abstract class SocialChannelDataSource {
  Future<ResultState> signIn(ChannelSendData data);

  Future<ResultState> signOut(ChannelSendData data);

  Future<ResultState> signDelete(ChannelSendData data);

  Future<ResultState> share(ChannelSendData data);

  Future<ResultState> openMap(ChannelSendData data);

  Future<ResultState> openNavi(ChannelSendData data);
}
