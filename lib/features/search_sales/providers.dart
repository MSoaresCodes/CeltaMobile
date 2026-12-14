import 'package:celta_inventario/core/providers/http/http.dart';
import 'package:celta_inventario/features/search_sales/data/datasource/datasource.dart';
import 'package:celta_inventario/features/search_sales/data/repositories/repositories.dart';
import 'package:celta_inventario/features/search_sales/domain/repositories/repositories.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'providers.g.dart';

@riverpod
IEcSaleMovementDatasource ecSaleMovementDatasource(Ref ref) =>
    EcSaleMovementDatasource(ref.watch(httpClientProvider));

@riverpod
IEcSaleMovementRepository ecSaleMovementRepository(Ref ref) =>
    EcSaleMovementRepositoryImpl(ref.watch(ecSaleMovementDatasourceProvider));
