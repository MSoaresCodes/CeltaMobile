import 'package:celta_inventario/core/domain/contracts/contracts.dart';
import 'package:celta_inventario/core/domain/entities/entities.dart';
import 'package:celta_inventario/core/domain/errors/errors.dart';
import 'package:celta_inventario/features/search_sales/data/datasource/datasource.dart';
import 'package:celta_inventario/features/search_sales/data/models/models.dart';
import 'package:celta_inventario/features/search_sales/domain/entities/entities.dart';
import 'package:celta_inventario/features/search_sales/domain/errors/errors.dart';
import 'package:celta_inventario/features/search_sales/domain/repositories/repositories.dart';

class EcPaymentChangeRepositoryImpl implements IEcPaymentChangeRepository {
  final IEcPaymentChangeDatasource _datasource;

  const EcPaymentChangeRepositoryImpl(this._datasource);

  @override
  Future<PaymentChangeContextEntity> getPaymentChangeContext(
    EcRequestParams params,
    PaymentChangeSelectionEntity selection,
  ) async {
    final context = _requireModel(
      await _datasource.getPaymentChangeContext(params, selection),
    );
    if (context.enterpriseId != selection.enterpriseId ||
        context.movementId != selection.movementId) {
      throw PaymentChangeFailureCode.invalidResponse;
    }
    return context.toEntity();
  }

  @override
  Future<PaymentChangeGroupEntity> generatePaymentInstallments(
    EcRequestParams params,
    PaymentChangeGenerationInputEntity input,
  ) async {
    final group = _requireModel(
      await _datasource.generatePaymentInstallments(params, input),
    );
    if (group.representation != input.representation) {
      throw PaymentChangeFailureCode.invalidResponse;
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
    final PaymentChangeResponse<SaleMovementItemModel> response;
    try {
      response = await _datasource.changePayments(
        params,
        input,
        customerPassword: customerPassword,
        cancelToken: cancelToken,
      );
    } catch (error) {
      if (error is! HttpError && error != HttpError.serverError) rethrow;
      throw PaymentChangeFailureCode.deliveryUnknown;
    }
    if (response.statusCode == 204) return null;
    final sale = _requireModel(response, saving: true);
    if (sale.id != input.movementId ||
        sale.enterpriseId != input.enterpriseId) {
      throw PaymentChangeFailureCode.deliveryUnknown;
    }
    return sale.toEntity();
  }

  T _requireModel<T extends Object>(
    PaymentChangeResponse<T> response, {
    bool saving = false,
  }) {
    final status = response.statusCode;
    if (status == 200) {
      final model = response.model;
      if (model != null) return model;
      throw saving
          ? PaymentChangeFailureCode.deliveryUnknown
          : PaymentChangeFailureCode.invalidResponse;
    }
    final code = PaymentChangeFailureCode.fromWireValue(response.code);
    if (code == PaymentChangeFailureCode.paymentChangeBlocked &&
        response.reason != null) {
      throw PaymentChangeBlockReason.fromWireValue(response.reason!);
    }
    if (saving &&
        (status < 400 || status >= 500) &&
        !code.requiresSaveRecheck) {
      throw PaymentChangeFailureCode.deliveryUnknown;
    }
    if (code != PaymentChangeFailureCode.unknown) throw code;
    throw switch (status) {
      403 => PaymentChangeFailureCode.accessDenied,
      404 => PaymentChangeFailureCode.movementNotFound,
      409 => PaymentChangeFailureCode.staleRevision,
      422 => PaymentChangeFailureCode.unsupportedPrecision,
      _ => PaymentChangeFailureCode.unknown,
    };
  }
}
