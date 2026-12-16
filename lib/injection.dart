import 'package:get_it/get_it.dart';
import 'package:dio/dio.dart';
import 'package:pantry/blocs/favorites_cubit.dart';
import 'package:pantry/blocs/search_bloc.dart';
import 'package:pantry/blocs/stock_cubit.dart';
import 'package:pantry/core/api_client.dart';
import 'package:pantry/data/product_repository.dart';

final getIt = GetIt.instance;

void configureDependencies() {
  getIt.registerLazySingleton<Dio>(createDio);

  getIt.registerLazySingleton<ProductRepository>(() => ProductRepository(getIt<Dio>()));

  getIt.registerFactory<SearchBloc>(() => SearchBloc(getIt<ProductRepository>()));

  getIt.registerLazySingleton<StockCubit>(StockCubit.new);

  getIt.registerLazySingleton<FavoritesCubit>(FavoritesCubit.new);
}