import 'package:celta_inventario/core/providers/ec_request_params/ec_request_params.dart';
import 'package:celta_inventario/features/search_sales/domain/entities/entities.dart';
import 'package:celta_inventario/features/search_sales/providers.dart';
import 'package:celta_inventario/utils/extensions/extensions.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'sale_movement_details_controller.g.dart';

@riverpod
class SaleMovementDetails extends _$SaleMovementDetails {
  @override
  Future<SaleMovementItemEntity?> build(SaleMovementQuery query) async {
    assert(query.includesDetails);
    ref.cache(60);
    final repository = ref.watch(ecSaleMovementRepositoryProvider);
    final params = await ref.watch(
      ecRequestParamsProvider().selectAsync((params) => params),
    );
    final result = await repository.search(params, query);

    // A legacy coupon can identify multiple sales across registers.
    final movementId = query.movementId;
    if (movementId == null && result.totalRecords != 1) return null;

    return result.collection
        .where(
          (sale) =>
              sale.enterpriseId == query.enterpriseId &&
              (sale.id ?? 0) > 0 &&
              (movementId == null || sale.id == movementId),
        )
        .singleOrNull;
  }

  void updateSale(SaleMovementItemEntity sale) {
    final current = state.asData?.value;
    if (current == null ||
        current.enterpriseId != sale.enterpriseId ||
        current.id != sale.id) {
      return;
    }
    state = AsyncData(sale);
  }
}
