import 'dart:convert';
import 'dart:io';

import 'package:common_util/base_log.dart';
import 'package:core_data/repository/external/external_repository.dart';
import 'package:injectable/injectable.dart';

@injectable
class GetStoreVersionUseCase {
  final ExternalRepository _repository;

  GetStoreVersionUseCase(this._repository);

  Future<bool> invoke(String currentVersion, String path) async =>
      await _repository
          .getStoreVersion(path)
          .then((response) {
            String? storeVersion;
            if (Platform.isAndroid) {
              final regExp = RegExp(
                r'\[\[\["(\d+\.\d+(\.[a-z]+)?(\.([^"]|\\")*)?)"\]\]',
              );
              storeVersion = regExp.firstMatch(response)?.group(1);
            } else if (Platform.isIOS) {
              final data = json.decode(response);
              storeVersion = data['results'][0]['version'];
            }
            final current = currentVersion.split('.');
            final store = storeVersion?.split('.');
            if (store != null) {
              // 자리 수가 다르면(예: 1.2 / 1.2.1) 부족한 자리를 0으로 보고 비교한다.
              int part(List<String> v, int i) => i < v.length ? int.parse(v[i]) : 0;
              for (int i = 0; i < 3; i++) {
                final currentIndex = part(current, i);
                final storeIndex = part(store, i);
                if (currentIndex > storeIndex) {
                  break;
                } else if (currentIndex < storeIndex) {
                  return true;
                }
              }
            }
            return false;
          })
          .onError((e, _) {
            BaseLog.debugLog(e);
            return false;
          });
}
