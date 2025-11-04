import 'package:common_model/common/channel/send/channel_send_data.dart';
import 'package:common_model/state/result_state.dart';

abstract class NetworkChannelDataSource {
  Stream<ResultState> registerNetwork(ChannelSendData data);
  Future<ResultState> unRegisterNetwork(ChannelSendData data);
}
