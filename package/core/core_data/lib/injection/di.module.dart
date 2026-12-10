// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// coverage:ignore-file

// ignore_for_file: no_leading_underscores_for_library_prefixes

import 'dart:async' as _i687;

import 'package:core_channel/datasource/common/common_channel_data_source.dart'
    as _i605;
import 'package:core_channel/datasource/file/file_channel_data_source.dart'
    as _i973;
import 'package:core_channel/datasource/firebase/firebase_channel_data_source.dart'
    as _i966;
import 'package:core_channel/datasource/network/network_channel_data_source.dart'
    as _i432;
import 'package:core_channel/datasource/social/social_channel_data_source.dart'
    as _i1064;
import 'package:core_data/repository/common/common_repository.dart' as _i238;
import 'package:core_data/repository/common/common_repository_impl.dart'
    as _i474;
import 'package:core_data/repository/external/external_repository.dart'
    as _i535;
import 'package:core_data/repository/external/external_repository_impl.dart'
    as _i430;
import 'package:core_data/repository/file/file_repository.dart' as _i77;
import 'package:core_data/repository/file/file_repository_impl.dart' as _i719;
import 'package:core_data/repository/firebase/firebase_repository.dart'
    as _i969;
import 'package:core_data/repository/firebase/firebase_repository_impl.dart'
    as _i924;
import 'package:core_data/repository/geocoding/geocoding_repository.dart'
    as _i456;
import 'package:core_data/repository/geocoding/geocoding_repository_impl.dart'
    as _i582;
import 'package:core_data/repository/network/network_repository.dart' as _i896;
import 'package:core_data/repository/network/network_repository_impl.dart'
    as _i499;
import 'package:core_data/repository/social/social_repository.dart' as _i560;
import 'package:core_data/repository/social/social_repository_impl.dart'
    as _i606;
import 'package:core_data/usecase/common/app_link/bloc/app_link_bloc.dart'
    as _i822;
import 'package:core_data/usecase/common/external_link/cubit/open_external_link_cubit.dart'
    as _i173;
import 'package:core_data/usecase/common/external_link/open_external_link_use_case.dart'
    as _i231;
import 'package:core_data/usecase/common/get_package_info_use_case.dart'
    as _i197;
import 'package:core_data/usecase/common/permission/cubit/permission_cubit.dart'
    as _i848;
import 'package:core_data/usecase/common/permission/open_settings_use_case.dart'
    as _i135;
import 'package:core_data/usecase/common/permission/request_permission_use_case.dart'
    as _i275;
import 'package:core_data/usecase/common/preferences/cubit/preferences_cubit.dart'
    as _i564;
import 'package:core_data/usecase/common/preferences/get_preferences_use_case.dart'
    as _i230;
import 'package:core_data/usecase/common/preferences/put_preferences_use_case.dart'
    as _i869;
import 'package:core_data/usecase/external/get_store_version_use_case.dart'
    as _i385;
import 'package:core_data/usecase/firebase/cubit/firebase_cubit.dart' as _i18;
import 'package:core_data/usecase/firebase/get_remote_config_use_case.dart'
    as _i837;
import 'package:core_data/usecase/firebase/get_token_use_case.dart' as _i382;
import 'package:core_data/usecase/geocoding/forward_geocoding_use_case.dart'
    as _i756;
import 'package:core_data/usecase/geocoding/reverse_geocoding_use_case.dart'
    as _i287;
import 'package:core_data/usecase/social/open_map/cubit/open_map_cubit.dart'
    as _i883;
import 'package:core_data/usecase/social/open_map/open_map_use_case.dart'
    as _i475;
import 'package:core_data/usecase/social/share/cubit/share_cubit.dart' as _i858;
import 'package:core_data/usecase/social/share/share_use_case.dart' as _i196;
import 'package:core_data/usecase/social/sign/cubit/sign_cubit.dart' as _i770;
import 'package:core_data/usecase/social/sign/sign_in_use_case.dart' as _i495;
import 'package:core_data/usecase/social/sign/sign_out_use_case.dart' as _i547;
import 'package:core_data/usecase/util/file/bloc/download/file_download_bloc.dart'
    as _i735;
import 'package:core_data/usecase/util/file/file_download_use_case.dart'
    as _i584;
import 'package:core_data/usecase/util/image/cubit/image_cubit.dart' as _i965;
import 'package:core_data/usecase/util/network/bloc/network_bloc.dart' as _i732;
import 'package:core_data/usecase/util/network/register_network_use_case.dart'
    as _i864;
import 'package:core_data/usecase/util/network/un_register_network_use_case.dart'
    as _i885;
import 'package:core_network/datasource/common/common_remote_data_source.dart'
    as _i985;
import 'package:core_network/datasource/external/external_remote_data_source.dart'
    as _i100;
import 'package:core_network/datasource/geocoding/geocoding_remote_data_source.dart'
    as _i92;
import 'package:injectable/injectable.dart' as _i526;

class CoreDataPackageModule extends _i526.MicroPackageModule {
// initializes the registration of main-scope dependencies inside of GetIt
  @override
  _i687.FutureOr<void> init(_i526.GetItHelper gh) {
    gh.factory<_i965.ImageCubit>(() => _i965.ImageCubit());
    gh.lazySingleton<_i822.AppLinkBloc>(() => _i822.AppLinkBloc());
    gh.lazySingleton<_i238.CommonRepository>(() => _i474.CommonRepositoryImpl(
          gh<_i985.CommonRemoteDataSource>(),
          gh<_i605.CommonChannelDataSource>(),
        ));
    gh.lazySingleton<_i896.NetworkRepository>(() =>
        _i499.NetworkRepositoryImpl(gh<_i432.NetworkChannelDataSource>()));
    gh.lazySingleton<_i535.ExternalRepository>(() =>
        _i430.ExternalRepositoryImpl(gh<_i100.ExternalRemoteDataSource>()));
    gh.factory<_i231.OpenExternalLinkUseCase>(
        () => _i231.OpenExternalLinkUseCase(gh<_i238.CommonRepository>()));
    gh.factory<_i197.GetPackageInfoUseCase>(
        () => _i197.GetPackageInfoUseCase(gh<_i238.CommonRepository>()));
    gh.factory<_i135.OpenSettingsUseCase>(
        () => _i135.OpenSettingsUseCase(gh<_i238.CommonRepository>()));
    gh.factory<_i275.RequestPermissionUseCase>(
        () => _i275.RequestPermissionUseCase(gh<_i238.CommonRepository>()));
    gh.factory<_i230.GetPreferencesUseCase>(
        () => _i230.GetPreferencesUseCase(gh<_i238.CommonRepository>()));
    gh.factory<_i869.PutPreferencesUseCase>(
        () => _i869.PutPreferencesUseCase(gh<_i238.CommonRepository>()));
    gh.lazySingleton<_i969.FirebaseRepository>(() =>
        _i924.FirebaseRepositoryImpl(gh<_i966.FirebaseChannelDataSource>()));
    gh.factory<_i837.GetRemoteConfigUseCase>(
        () => _i837.GetRemoteConfigUseCase(gh<_i969.FirebaseRepository>()));
    gh.factory<_i382.GetTokenUseCase>(
        () => _i382.GetTokenUseCase(gh<_i969.FirebaseRepository>()));
    gh.lazySingleton<_i564.PreferencesCubit>(() => _i564.PreferencesCubit(
          gh<_i869.PutPreferencesUseCase>(),
          gh<_i230.GetPreferencesUseCase>(),
        ));
    gh.factory<_i385.GetStoreVersionUseCase>(
        () => _i385.GetStoreVersionUseCase(gh<_i535.ExternalRepository>()));
    gh.factory<_i173.OpenExternalLinkCubit>(
        () => _i173.OpenExternalLinkCubit(gh<_i231.OpenExternalLinkUseCase>()));
    gh.lazySingleton<_i77.FileRepository>(
        () => _i719.FileRepositoryImpl(gh<_i973.FileChannelDataSource>()));
    gh.factory<_i18.FirebaseCubit>(
        () => _i18.FirebaseCubit(gh<_i382.GetTokenUseCase>()));
    gh.lazySingleton<_i456.GeocodingRepository>(() =>
        _i582.GeocodingRepositoryImpl(gh<_i92.GeocodingRemoteDataSource>()));
    gh.lazySingleton<_i560.SocialRepository>(
        () => _i606.SocialRepositoryImpl(gh<_i1064.SocialChannelDataSource>()));
    gh.factory<_i475.OpenMapUseCase>(
        () => _i475.OpenMapUseCase(gh<_i560.SocialRepository>()));
    gh.factory<_i196.ShareUseCase>(
        () => _i196.ShareUseCase(gh<_i560.SocialRepository>()));
    gh.factory<_i495.SignInUseCase>(
        () => _i495.SignInUseCase(gh<_i560.SocialRepository>()));
    gh.factory<_i547.SignOutUseCase>(
        () => _i547.SignOutUseCase(gh<_i560.SocialRepository>()));
    gh.factory<_i883.OpenMapCubit>(
        () => _i883.OpenMapCubit(gh<_i475.OpenMapUseCase>()));
    gh.factory<_i770.SignCubit>(() => _i770.SignCubit(
          gh<_i495.SignInUseCase>(),
          gh<_i547.SignOutUseCase>(),
        ));
    gh.lazySingleton<_i848.PermissionCubit>(() => _i848.PermissionCubit(
          gh<_i275.RequestPermissionUseCase>(),
          gh<_i135.OpenSettingsUseCase>(),
        ));
    gh.factory<_i864.RegisterNetworkUseCase>(
        () => _i864.RegisterNetworkUseCase(gh<_i896.NetworkRepository>()));
    gh.factory<_i885.UnRegisterNetworkUseCase>(
        () => _i885.UnRegisterNetworkUseCase(gh<_i896.NetworkRepository>()));
    gh.factory<_i732.NetworkBloc>(() => _i732.NetworkBloc(
          gh<_i864.RegisterNetworkUseCase>(),
          gh<_i885.UnRegisterNetworkUseCase>(),
          gh<_i837.GetRemoteConfigUseCase>(),
        ));
    gh.factory<_i756.ForwardGeocodingUseCase>(
        () => _i756.ForwardGeocodingUseCase(gh<_i456.GeocodingRepository>()));
    gh.factory<_i287.ReverseGeocodingUseCase>(
        () => _i287.ReverseGeocodingUseCase(gh<_i456.GeocodingRepository>()));
    gh.factory<_i584.FileDownloadUseCase>(
        () => _i584.FileDownloadUseCase(gh<_i77.FileRepository>()));
    gh.lazySingleton<_i858.ShareCubit>(
        () => _i858.ShareCubit(gh<_i196.ShareUseCase>()));
    gh.lazySingleton<_i735.FileDownloadBloc>(
        () => _i735.FileDownloadBloc(gh<_i584.FileDownloadUseCase>()));
  }
}
