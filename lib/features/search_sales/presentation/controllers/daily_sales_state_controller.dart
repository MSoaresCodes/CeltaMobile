import 'package:celta_inventario/core/providers/ec_request_params/ec_request_params.dart';
import 'package:celta_inventario/features/search_sales/domain/entities/entities.dart';
import 'package:celta_inventario/features/search_sales/providers.dart';
import 'package:celta_inventario/utils/extensions/extensions.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'daily_sales_state_controller.g.dart';

@riverpod
Future<SaleMovementEntity> dailySales(Ref ref, SaleMovementQuery query) async {
  final repository = ref.watch(ecSaleMovementRepositoryProvider);
  // Subsequent pages are already retained by DailySalesResultsController.
  if (query.page == 1) ref.cache();
  final pendingPage = query.page == 1 ? null : ref.keepAlive();
  try {
    final params = await ref.watch(ecRequestParamsProvider().future);
    return await repository.search(params, query);
  } finally {
    pendingPage?.close();
  }
}
