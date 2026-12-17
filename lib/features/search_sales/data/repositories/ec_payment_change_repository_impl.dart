import 'package:celta_inventario/core/domain/contracts/contracts.dart';
import 'package:celta_inventario/core/domain/entities/entities.dart';
import 'package:celta_inventario/features/search_sales/data/datasource/datasource.dart';
import 'package:celta_inventario/features/search_sales/domain/entities/entities.dart';
import 'package:celta_inventario/features/search_sales/domain/errors/errors.dart';
import 'package:celta_inventario/features/search_sales/domain/repositories/repositories.dart';

class EcPaymentChangeRepositoryImpl implements IEcPaymentChangeRepository {
  final IEcPaymentChangeDatasource _datasource;

  const EcPaymentChangeRepositoryImpl(this._datasource);

  static const _invalidResponse = PaymentChangeResponseException(
    statusCode: 200,
    failure: PaymentChangeFailureEntity(
      code: PaymentChangeFailureCode.invalidResponse,
    ),
  );

  @override
  Future<PaymentChangeContextEntity> getPaymentChangeContext(
    EcRequestParams params,
    PaymentChangeSelectionEntity selection,
  ) async {
    final context = await _datasource.getPaymentChangeContext(
      params,
      selection,
    );
    if (context.enterpriseId != selection.enterpriseId ||
        context.movementId != selection.movementId) {
      throw _invalidResponse;
    }
    return context.toEntity();
  }

  @override
  Future<PaymentChangeGroupEntity> generatePaymentInstallments(
    EcRequestParams params,
    PaymentChangeGenerationInputEntity input,
  ) async {
    final group = await _datasource.generatePaymentInstallments(params, input);
    if (group.representation != input.representation) {
      throw _invalidResponse;
    }
    return group.toEntity();
  }

  @override
  Future<SaleMovementItemEntity?> changePayments(
    EcRequestParams params,
    PaymentChangeSaveInputEntity input, {
    String? customerPassword,
    CancelToken? cancelToken,
  }) async {
    final outcome = await _datasource.changePayments(
      params,
      input,
      customerPassword: customerPassword,
      cancelToken: cancelToken,
    );
    return switch (outcome) {
      PaymentChangeCommittedEntity(:final sale) => sale,
      PaymentChangeSaveException() => throw outcome,
    };
  }
}
