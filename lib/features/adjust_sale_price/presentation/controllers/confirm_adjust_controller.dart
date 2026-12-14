import 'dart:async';

import 'package:celta_inventario/core/domain/entities/entities.dart';
import 'package:celta_inventario/core/domain/errors/errors.dart';
import 'package:celta_inventario/core/presentation/controllers/app_usage/app_usage.dart';
import 'package:celta_inventario/core/presentation/controllers/user_session/user_session.dart';
import 'package:celta_inventario/features/adjust_sale_price/domain/entities/entities.dart';
import 'package:celta_inventario/features/adjust_sale_price/presentation/controllers/controllers.dart';
import 'package:celta_inventario/features/adjust_sale_price/providers.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'confirm_adjust_controller.g.dart';

@riverpod
class ConfirmAdjustController extends _$ConfirmAdjustController {
  @override
  FutureOr<void> build() {}

  Future<void> confirm({
    required int enterpriseCode,
    required String plu,
    required double price,
    required DateTime now,
  }) async {
    if (state.isLoading) return;
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(() async {
      final uiProvider = uIStateControllerProvider(enterpriseCode, plu);
      final uiState = await ref.read(uiProvider.future);
      final userSession = await ref.watch(validatedUserSessionProvider.future);
      final productProvider = selectedProductStateControllerProvider(
        enterpriseCode,
        plu,
      );
      final selectedProduct = await ref.read(productProvider.future);
      final currentEdit = ref.read(uiProvider);
      if (!uiState.canSubmit ||
          selectedProduct == null ||
          currentEdit.isLoading ||
          currentEdit.asData?.value != uiState) {
        throw HttpError.invalidData();
      }

      ref
          .read(appUsageStateControllerProvider.notifier)
          .addUsage(UsageType.adjustSalePrice);

      await ref
          .read(soapAdjustSalePriceRepositoryProvider)
          .confirm(
            workingUrl: userSession!.enterprise!.workingUrl!,
            crossIdentity: userSession.user.CrossIdentity_Usuario!,
            enterpriseCode: enterpriseCode,
            productCode: selectedProduct.ProductCode!,
            productPackingCode: selectedProduct.ProductPackingCode!,
            priceTypeCode: uiState.selectedTable!.code,
            replications: uiState.selectedReplications.toList(),
            offerParams: uiState.selectedPriceType == PriceType.offer
                ? OfferParams(
                    price: price,
                    effectuationDateOffer: uiState.selectedStartDate,
                    endDateOffer: uiState.selectedEndDate,
                  )
                : null,
            retailParams: uiState.selectedPriceType == PriceType.sale
                ? RetailParams(
                    price: price,
                    effectuationDatePrice: uiState.selectedStartDate,
                  )
                : null,
            now: now,
          );
      if (ref.mounted) {
        await ref
            .read(productProvider.notifier)
            .refreshAfterWrite(
              productCode: selectedProduct.ProductCode!,
              productPackingCode: selectedProduct.ProductPackingCode!,
            );
      }
    });
  }
}
