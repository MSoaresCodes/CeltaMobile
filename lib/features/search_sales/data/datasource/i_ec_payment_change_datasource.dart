import 'package:celta_inventario/core/domain/contracts/contracts.dart';
import 'package:celta_inventario/core/domain/entities/entities.dart';
import 'package:celta_inventario/features/search_sales/data/models/models.dart';
import 'package:celta_inventario/features/search_sales/domain/entities/entities.dart';

typedef PaymentChangeResponse<T> = ({
  int statusCode,
  T? model,
  String? code,
  String? reason,
});

abstract interface class IEcPaymentChangeDatasource {
  Future<PaymentChangeResponse<PaymentChangeDraftModel>> previewPayments(
    EcRequestParams params,
    PaymentChangeSaveInputEntity input,
  );

  Future<PaymentChangeResponse<PaymentChangeContextModel>>
  getPaymentChangeContext(
    EcRequestParams params,
    PaymentChangeSelectionEntity selection,
  );

  Future<PaymentChangeResponse<PaymentChangeGroupModel>>
  generatePaymentInstallments(
    EcRequestParams params,
    PaymentChangeGenerationInputEntity input,
  );

  Future<PaymentChangeResponse<SaleMovementItemModel>> changePayments(
    EcRequestParams params,
    PaymentChangeSaveInputEntity input, {
    String? customerPassword,
    CancelToken? cancelToken,
  });
}
