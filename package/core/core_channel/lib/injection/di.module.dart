// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// coverage:ignore-file

// ignore_for_file: no_leading_underscores_for_library_prefixes

import 'dart:async' as _i687;

import 'package:core_channel/datasource/common/common_channel_data_source.dart'
    as _i605;
import 'package:core_channel/datasource/common/common_channel_data_source_impl.dart'
    as _i798;
import 'package:core_channel/datasource/file/file_channel_data_source.dart'
    as _i973;
import 'package:core_channel/datasource/file/file_channel_data_source_impl.dart'
    as _i882;
import 'package:core_channel/datasource/firebase/firebase_channel_data_source.dart'
    as _i966;
import 'package:core_channel/datasource/firebase/firebase_channel_data_source_impl.dart'
    as _i237;
import 'package:core_channel/datasource/network/network_channel_data_source.dart'
    as _i432;
import 'package:core_channel/datasource/network/network_channel_data_source_impl.dart'
    as _i1051;
import 'package:core_channel/datasource/social/social_channel_data_source.dart'
    as _i1064;
import 'package:core_channel/datasource/social/social_channel_data_source_impl.dart'
    as _i131;
import 'package:core_channel/service/common_service.dart' as _i746;
import 'package:core_channel/service/file_service.dart' as _i634;
import 'package:core_channel/service/firebase_service.dart' as _i8;
import 'package:core_channel/service/network_service.dart' as _i969;
import 'package:core_channel/service/social_service.dart' as _i404;
import 'package:injectable/injectable.dart' as _i526;

class CoreChannelPackageModule extends _i526.MicroPackageModule {
// initializes the registration of main-scope dependencies inside of GetIt
  @override
  _i687.FutureOr<void> init(_i526.GetItHelper gh) {
    gh.singleton<_i746.CommonService>(() => _i746.CommonService());
    gh.singleton<_i634.FileService>(() => _i634.FileService());
    gh.singleton<_i8.FirebaseService>(() => _i8.FirebaseService());
    gh.singleton<_i969.NetworkService>(() => _i969.NetworkService());
    gh.singleton<_i404.SocialService>(() => _i404.SocialService());
    gh.singleton<_i605.CommonChannelDataSource>(
        () => _i798.CommonChannelDataSourceImpl(gh<_i746.CommonService>()));
    gh.singleton<_i1064.SocialChannelDataSource>(
        () => _i131.SocialChannelDataSourceImpl(gh<_i404.SocialService>()));
    gh.singleton<_i973.FileChannelDataSource>(
        () => _i882.FileChannelDataSourceImpl(gh<_i634.FileService>()));
    gh.singleton<_i966.FirebaseChannelDataSource>(
        () => _i237.FirebaseChannelDataSourceImpl(gh<_i8.FirebaseService>()));
    gh.singleton<_i432.NetworkChannelDataSource>(
        () => _i1051.NetworkChannelDataSourceImpl(gh<_i969.NetworkService>()));
  }
}
