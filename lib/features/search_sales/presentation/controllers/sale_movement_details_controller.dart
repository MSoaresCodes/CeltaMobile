import 'package:celta_inventario/core/providers/ec_request_params/ec_request_params.dart';
import 'package:celta_inventario/features/search_sales/domain/entities/entities.dart';
import 'package:celta_inventario/features/search_sales/providers.dart';
import 'package:celta_inventario/utils/extensions/extensions.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'sale_movement_details_controller.g.dart';

@riverpod
Future<SaleMovementItemEntity?> saleMovementDetails(
  Ref ref,
  SaleMovementQuery query,
) async {
  ref.cache(60);
  final repository = ref.watch(ecSaleMovementRepositoryProvider);
  final params = await ref.watch(ecRequestParamsProvider().future);
  final result = await repository.search(params, query);
  return result.collection.firstOrNull;
}
