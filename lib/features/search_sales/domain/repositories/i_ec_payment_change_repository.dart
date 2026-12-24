import 'package:celta_inventario/core/domain/contracts/contracts.dart';
import 'package:celta_inventario/core/domain/entities/entities.dart';
import 'package:celta_inventario/features/search_sales/domain/entities/entities.dart';

abstract interface class IEcPaymentChangeRepository {
  Future<PaymentChangeDraftEntity> previewPayments(
    EcRequestParams params,
    PaymentChangeSaveInputEntity input,
  );

  Future<PaymentChangeContextEntity> getPaymentChangeContext(
    EcRequestParams params,
    PaymentChangeSelectionEntity selection,
  );

  Future<PaymentChangeGroupEntity> generatePaymentInstallments(
    EcRequestParams params,
    PaymentChangeGenerationInputEntity input,
  );

  /// Returns the updated sale, or null when Commerce committed without details.
  /// Throws a payment failure code or a specific block reason on failure.
  Future<SaleMovementItemEntity?> changePayments(
    EcRequestParams params,
    PaymentChangeSaveInputEntity input, {
    String? customerPassword,
    CancelToken? cancelToken,
  });
}
