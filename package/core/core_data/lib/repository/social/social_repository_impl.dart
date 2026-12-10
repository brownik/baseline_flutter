import 'package:common_model/common/channel/send/channel_send_data.dart';
import 'package:common_model/state/result_state.dart';
import 'package:core_channel/datasource/social/social_channel_data_source.dart';
import 'package:injectable/injectable.dart';

import 'social_repository.dart';

@LazySingleton(as: SocialRepository)
class SocialRepositoryImpl implements SocialRepository {
  final SocialChannelDataSource _datasource;

  SocialRepositoryImpl(
    this._datasource,
  );

  @override
  Future<ResultState> signIn(ChannelSendData data) => _datasource.signIn(data);

  @override
  Future<ResultState> signOut(ChannelSendData data) =>
      _datasource.signOut(data);

  @override
  Future<ResultState> share(ChannelSendData data) => _datasource.share(data);

  @override
  Future<ResultState> openMap(ChannelSendData data) =>
      _datasource.openMap(data);

  @override
  Future<ResultState> openNavi(ChannelSendData data) =>
      _datasource.openNavi(data);
}
