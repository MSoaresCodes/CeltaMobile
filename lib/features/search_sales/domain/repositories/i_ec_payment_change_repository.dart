import 'package:celta_inventario/core/domain/contracts/contracts.dart';
import 'package:celta_inventario/core/domain/entities/entities.dart';
import 'package:celta_inventario/features/search_sales/domain/entities/entities.dart';

abstract interface class IEcPaymentChangeRepository {
  Future<PaymentChangeContextEntity> getPaymentChangeContext(
    EcRequestParams params,
    PaymentChangeSelectionEntity selection,
  );

  Future<PaymentChangeGroupEntity> generatePaymentInstallments(
    EcRequestParams params,
    PaymentChangeGenerationInputEntity input,
  );

  Future<PaymentChangeSaveOutcomeEntity> changePayments(
    EcRequestParams params,
    PaymentChangeSaveInputEntity input, {
    String? customerPassword,
    CancelToken? cancelToken,
  });
}
