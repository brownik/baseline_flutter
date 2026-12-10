// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// coverage:ignore-file

// ignore_for_file: no_leading_underscores_for_library_prefixes

import 'dart:async' as _i687;

import 'package:feature_web/ui/cubit/main_web/main_web_cubit.dart' as _i558;
import 'package:feature_web/ui/dialog/web/cubit/sub_web_cubit.dart' as _i230;
import 'package:injectable/injectable.dart' as _i526;

class FeatureWebPackageModule extends _i526.MicroPackageModule {
// initializes the registration of main-scope dependencies inside of GetIt
  @override
  _i687.FutureOr<void> init(_i526.GetItHelper gh) {
    gh.factory<_i230.SubWebCubit>(() => _i230.SubWebCubit());
    gh.lazySingleton<_i558.MainWebCubit>(() => _i558.MainWebCubit());
  }
}
