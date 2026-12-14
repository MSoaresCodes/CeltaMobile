import 'package:celta_inventario/core/domain/entities/entities.dart';
import 'package:celta_inventario/core/presentation/controllers/user_session/user_session.dart';
import 'package:celta_inventario/features/adjust_sale_price/domain/entities/entities.dart';
import 'package:celta_inventario/features/adjust_sale_price/presentation/controllers/controllers.dart';
import 'package:celta_inventario/features/adjust_sale_price/providers.dart';
import 'package:celta_inventario/features/enterprises/presentation/controllers/controllers.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'finish_offer_controller.g.dart';

@riverpod
class FinishOfferController extends _$FinishOfferController {
  @override
  FutureOr<bool> build(
    int productPackingCode,
    int? enterpriseCode,
    int priceTypeCode,
  ) => false;

  Future<void> finish({
    required ProductEntity product,
    required DateTime now,
  }) async {
    if (state.isLoading || state.value == true) return;
    final keepAlive = ref.keepAlive();
    state = const AsyncValue.loading();
    final result = await AsyncValue.guard(() async {
      final selectedEnterprise = ref.read(
        selectedEnterpriseStateControllerProvider,
      );
      final targetEnterprise = enterpriseCode ?? selectedEnterprise!.Code!;

      final repository = ref.read(soapAdjustSalePriceRepositoryProvider);
      final userSession = await ref.read(validatedUserSessionProvider.future);

      await repository.confirm(
        workingUrl: userSession!.enterprise!.workingUrl!,
        crossIdentity: userSession.user.CrossIdentity_Usuario!,
        enterpriseCode: targetEnterprise,
        productCode: product.ProductCode!,
        productPackingCode: productPackingCode,
        priceTypeCode: priceTypeCode,
        replications: [],
        offerParams: OfferParams(
          price: 0,
          effectuationDateOffer: now,
          endDateOffer: null,
        ),
        retailParams: null,
        now: now,
      );
      final plu = product.PLU;
      if (ref.mounted && plu != null) {
        await ref
            .read(
              selectedProductStateControllerProvider(
                targetEnterprise,
                plu,
              ).notifier,
            )
            .refreshAfterWrite(
              productCode: product.ProductCode!,
              productPackingCode: productPackingCode,
            );
      }
      return true;
    });
    if (ref.mounted) state = result;
    keepAlive.close();
  }
}
