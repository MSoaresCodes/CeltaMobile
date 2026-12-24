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
  Future<PaymentChangeDraftEntity> previewPayments(
    EcRequestParams params,
    PaymentChangeSaveInputEntity input,
  ) async {
    final preview = _requireModel(
      await _datasource.previewPayments(params, input),
    ).toEntity();
    if (preview.groups.length != input.draft.groups.length ||
        preview.groups.isEmpty) {
      throw PaymentChangeFailureCode.invalidResponse;
    }
    for (final (index, group) in preview.groups.indexed) {
      final source = input.draft.groups[index];
      if (group.representation != source.representation ||
          group.dueCents != source.dueCents ||
          group.portions.isEmpty ||
          group.portions.fold<int>(0, (sum, row) => sum + row.amountCents) !=
              source.dueCents ||
          group.portions.any(
            (row) =>
                row.amountCents <= 0 ||
                row.allocations.fold<int>(0, (sum, a) => sum + a.amountCents) !=
                    row.amountCents,
          )) {
        throw PaymentChangeFailureCode.invalidResponse;
      }
    }
    return preview;
  }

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
    final statusFailure = switch (status) {
      403 => PaymentChangeFailureCode.accessDenied,
      404 => PaymentChangeFailureCode.movementNotFound,
      409 => PaymentChangeFailureCode.staleRevision,
      422 => PaymentChangeFailureCode.unsupportedPrecision,
      _ => PaymentChangeFailureCode.unknown,
    };
    if (saving) {
      // A conflicting body must not turn a denial or uncertain write into a retry.
      switch (status) {
        case 403 || 404 || 422:
        case 409 when code != PaymentChangeFailureCode.paymentChangeBlocked:
          throw statusFailure;
        case < 400 || >= 500:
          throw code.requiresSaveRecheck
              ? code
              : PaymentChangeFailureCode.deliveryUnknown;
      }
    }
    if (code == PaymentChangeFailureCode.paymentChangeBlocked &&
        response.reason != null) {
      throw PaymentChangeBlockReason.fromWireValue(response.reason!);
    }
    final reason = response.reason?.trim();
    if (status == 400 &&
        reason != null &&
        reason.isNotEmpty &&
        (code == PaymentChangeFailureCode.invalidPayment ||
            code == PaymentChangeFailureCode.insufficientCredit)) {
      throw PaymentValidationFailure(code, reason);
    }
    if (code != PaymentChangeFailureCode.unknown) throw code;
    throw statusFailure;
  }
}
