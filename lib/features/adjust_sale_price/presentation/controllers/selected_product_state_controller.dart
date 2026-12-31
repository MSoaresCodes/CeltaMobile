import 'dart:async';

import 'package:celta_inventario/core/domain/entities/entities.dart';
import 'package:celta_inventario/core/domain/errors/errors.dart';
import 'package:celta_inventario/core/presentation/controllers/enterprises/enterprises.dart';
import 'package:celta_inventario/core/presentation/controllers/products/products.dart';
import 'package:celta_inventario/core/presentation/controllers/user_session/user_session.dart';
import 'package:celta_inventario/core/providers/products/products.dart';
import 'package:celta_inventario/features/adjust_sale_price/presentation/controllers/controllers.dart';
import 'package:celta_inventario/utils/utils.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'selected_product_state_controller.g.dart';

@riverpod
class SelectedProductStateController extends _$SelectedProductStateController {
  @override
  FutureOr<ProductEntity?> build(int enterpriseCode, String plu) {
    ref.cache(1);
    //only the enough to don't lose the state while is changing the page
    return null;
  }

  Future<void> updateSelectedProduct(
    ProductEntity? product, {
    int? productPackingCode,
  }) async {
    if (product != null) {
      state = AsyncData(product);
      return;
    }
    state = const AsyncLoading<ProductEntity?>();
    final loading = state;
    final result = await AsyncValue.guard(
      () => _loadProduct(productPackingCode),
    );
    if (ref.mounted && identical(state, loading)) state = result;
  }

  // The editor still needs table-specific minimum and suggestion prices from CCS.
  Future<ProductEntity> _loadProduct(int? productPackingCode) async {
    if (productPackingCode != null && productPackingCode <= 0) {
      throw HttpError.invalidData();
    }
    final userSession = await ref.read(validatedUserSessionProvider.future);
    final enterprises = await ref.read(
      enterprisesStateControllerProvider(enterpriseCode: enterpriseCode).future,
    );
    final enterpriseEntity = enterprises.first;
    final products = await ref
        .read(soapLoadProductsRepositoryProvider)
        .load(
          workingUrl: userSession!.enterprise!.workingUrl!,
          crossIdentity: userSession.user.CrossIdentity_Usuario!,
          enterpriseEntity: enterpriseEntity,
          searchType: productPackingCode == null
              ? SearchType.dynamic
              : SearchType.exactProductPackingCode,
          getProductsDefaultParams: GetProductsJsonParams(
            searchValue: productPackingCode?.toString() ?? plu,
            routine: BsRoutine.adjustSalePrice,
            enterpriseCodes: [enterpriseCode],
          ),
        );

    final selected = products
        .where(
          (product) =>
              product.PLU == plu &&
              (productPackingCode == null ||
                  product.ProductPackingCode == productPackingCode),
        )
        .singleOrNull;
    if (selected == null ||
        selected.ProductCode == null ||
        selected.ProductPackingCode == null) {
      throw HttpError.invalidData();
    }
    return selected;
  }

  Future<void> refreshAfterWrite({
    required int productCode,
    required int productPackingCode,
  }) async {
    final beforeRefresh = state;
    final schedules = ref.read(
      priceSchedulesStateControllerProvider(enterpriseCode, plu).notifier,
    );
    final (packing, _, _) = await (
      AsyncValue.guard(() => _loadProduct(productPackingCode)),
      _refreshSummary(productCode, productPackingCode),
      schedules.getPriceSchedules(
        enterpriseCode: enterpriseCode,
        productCode: productCode,
        productPackingCode: productPackingCode,
      ),
    ).wait;
    if (!ref.mounted || !identical(state, beforeRefresh)) return;
    final refreshed = packing.asData?.value;
    if (refreshed == null) return;
    state = AsyncData(refreshed);
  }

  Future<void> _refreshSummary(int productCode, int packingCode) async {
    final key = SearchProductKey(
      enterpriseCode,
      BsRoutine.adjustSalePrice,
      Modules.adjustPrice,
    );
    final provider = paginatedProductSearchControllerProvider(key);
    if (!ref.exists(provider)) return;
    final list = ref.read(provider);
    final identity = ProductIdentityEntity(
      enterpriseCode: enterpriseCode,
      productCode: productCode,
      productPackingCode: packingCode,
    );
    if (!list.products.any((row) => row.identity == identity)) return;

    // Refresh only the edited packing. A failed read must not retry a successful write.
    final result = await AsyncValue.guard(() async {
      final params = await ref.read(
        productSearchRequestParamsProvider().future,
      );
      return ref
          .read(loadProductsRepositoryProvider)
          .search(
            params: params,
            searchParams: ProductSearchParams(
              enterpriseIds: [enterpriseCode],
              searchValue: packingCode.toString(),
              searchType: SearchType.exactProductPackingCode,
              routine: key.routine,
            ),
          );
    });
    if (!ref.mounted ||
        !ref.exists(provider) ||
        ref.read(provider).detailsContext != list.detailsContext) {
      return;
    }
    final controller = ref.read(provider.notifier);
    if (result.hasError && ProductSearchState.accessDenied(result.error!)) {
      controller.clear();
      return;
    }
    final row = result.asData?.value.collection.singleOrNull;
    if (row != null && row.identity == identity) controller.updateProduct(row);
  }
}
