import 'dart:async';

import 'package:celta_inventario/core/domain/entities/entities.dart';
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

  Future<void> updateSelectedProduct(ProductEntity? product) async {
    if (product != null) {
      state = AsyncData(product);
      return;
    }
    state = const AsyncLoading();
    final result = await AsyncValue.guard(_loadProduct);
    if (ref.mounted) state = result;
  }

  Future<ProductEntity> _loadProduct() async {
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
          searchType: SearchType.dynamic,
          getProductsDefaultParams: GetProductsJsonParams(
            searchValue: plu,
            routine: BsRoutine.adjustSalePrice,
            enterpriseCodes: [enterpriseCode],
          ),
        );

    return products.first;
  }

  Future<void> refreshAfterWrite({
    required int productCode,
    required int productPackingCode,
  }) async {
    final searchProvider = searchProductsStateControllerProvider(
      SearchProductKey(
        enterpriseCode,
        BsRoutine.adjustSalePrice,
        Modules.adjustPrice,
      ),
    );
    final schedules = ref.read(
      priceSchedulesStateControllerProvider(enterpriseCode, plu).notifier,
    );
    final (packing, _) = await (
      AsyncValue.guard(_loadProduct),
      schedules.getPriceSchedules(
        enterpriseCode: enterpriseCode,
        productCode: productCode,
        productPackingCode: productPackingCode,
      ),
    ).wait;
    if (!ref.mounted) return;
    final refreshed = packing.asData?.value;
    if (refreshed == null) return;
    state = AsyncData(refreshed);
    if (ref.exists(searchProvider)) {
      ref.read(searchProvider.notifier).updateProduct(refreshed);
    }
  }
}
