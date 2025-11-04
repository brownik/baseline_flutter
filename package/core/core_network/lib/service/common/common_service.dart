import 'package:common_model/common/api/common_api_data.dart';
import 'package:retrofit/retrofit.dart';
import 'package:dio/dio.dart';

part 'common_service.g.dart';

@RestApi()
abstract class CommonService {
  factory CommonService(final Dio dio) = _CommonService;
}
