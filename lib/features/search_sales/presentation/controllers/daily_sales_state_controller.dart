import 'package:celta_inventario/core/providers/ec_request_params/ec_request_params.dart';
import 'package:celta_inventario/features/search_sales/domain/entities/entities.dart';
import 'package:celta_inventario/features/search_sales/providers.dart';
import 'package:celta_inventario/utils/extensions/extensions.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'daily_sales_state_controller.g.dart';

@riverpod
Future<SaleMovementEntity> dailySales(Ref ref, SaleMovementQuery query) async {
  final repository = ref.watch(ecSaleMovementRepositoryProvider);
  ref.cache();
  final params = await ref.watch(ecRequestParamsProvider().future);
  return repository.search(params, query);
}
