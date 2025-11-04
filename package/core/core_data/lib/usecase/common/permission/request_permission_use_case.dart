import 'package:common_model/common/channel/send/channel_send_data.dart';
import 'package:common_model/common/permission/request/request_permission_data.dart';
import 'package:common_model/common/permission/result/result_permission_data.dart';
import 'package:common_model/state/result_state.dart';
import 'package:common_resource/strings/messages.dart';
import 'package:core_data/repository/common/common_repository.dart';
import 'package:injectable/injectable.dart';

@injectable
class RequestPermissionUseCase {
  final CommonRepository _repository;

  RequestPermissionUseCase(
    this._repository,
  );

  Future<ResultState<ResultPermissionData>> invoke(
      List<String> permissionNames) async {
    final sendData = ChannelSendData(
      key: 'requestPermission',
      data: RequestPermissionData(
        permissionNames: permissionNames,
      ).toJson(),
    );
    return await _repository.requestPermission(sendData).then(
      (result) {
        if (result is Success) {
          final resultData = ResultPermissionData.fromJson(result.data);
          return ResultState<ResultPermissionData>.Success(resultData);
        } else {
          return ResultState<ResultPermissionData>.Error(errorPermissionResult);
        }
      },
    );
  }
}
