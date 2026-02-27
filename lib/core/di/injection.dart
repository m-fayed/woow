import 'package:get_it/get_it.dart';
import 'package:flutter_shopppe/core/network/dio_client.dart';
import 'package:flutter_shopppe/features/home/data/datasources/home_api_service.dart';

final getIt = GetIt.instance;

Future<void> configureDependencies() async {
  getIt.registerSingleton<DioClient>(DioClient());
  getIt.registerSingleton<HomeApiService>(
    HomeApiService(getIt<DioClient>()),
  );
}