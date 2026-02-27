// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format width=80

// **************************************************************************
// InjectableConfigGenerator
// **************************************************************************

// ignore_for_file: type=lint
// coverage:ignore-file

// ignore_for_file: no_leading_underscores_for_library_prefixes
import 'package:flutter_shopppe/core/network/dio_client.dart' as _i819;
import 'package:flutter_shopppe/features/home/data/datasources/home_api_service.dart'
    as _i1037;
import 'package:get_it/get_it.dart' as _i174;
import 'package:injectable/injectable.dart' as _i526;

extension GetItInjectableX on _i174.GetIt {
  // initializes the registration of main-scope dependencies inside of GetIt
  _i174.GetIt init({
    String? environment,
    _i526.EnvironmentFilter? environmentFilter,
  }) {
    final gh = _i526.GetItHelper(this, environment, environmentFilter);
    gh.singleton<_i819.DioClient>(() => _i819.DioClient());
    gh.singleton<_i1037.HomeApiService>(
      () => _i1037.HomeApiService(gh<_i819.DioClient>()),
    );
    return this;
  }
}
