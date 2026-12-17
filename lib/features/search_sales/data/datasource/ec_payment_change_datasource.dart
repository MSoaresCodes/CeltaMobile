import 'dart:convert';

import 'package:celta_inventario/core/domain/contracts/contracts.dart';
import 'package:celta_inventario/core/domain/entities/entities.dart';
import 'package:celta_inventario/core/domain/errors/errors.dart';
import 'package:celta_inventario/features/search_sales/data/datasource/datasource.dart';
import 'package:celta_inventario/features/search_sales/data/models/models.dart';
import 'package:celta_inventario/features/search_sales/domain/entities/entities.dart';
import 'package:celta_inventario/features/search_sales/domain/errors/errors.dart';

class EcPaymentChangeDatasource implements IEcPaymentChangeDatasource {
  final HttpClient _httpClient;

  const EcPaymentChangeDatasource(this._httpClient);

  @override
  Future<PaymentChangeContextModel> getPaymentChangeContext(
    EcRequestParams params,
    PaymentChangeSelectionEntity selection,
  ) async {
    final response = await _post(
      params,
      'GetPaymentChangeContext',
      PaymentChangeSelectionModel.fromEntity(selection).toJson(),
    );
    return _decodeRead(response, PaymentChangeContextModel.fromJson);
  }

  @override
  Future<PaymentChangeGroupModel> generatePaymentInstallments(
    EcRequestParams params,
    PaymentChangeGenerationInputEntity input,
  ) async {
    final response = await _post(
      params,
      'GeneratePaymentInstallments',
      PaymentChangeGenerationInputModel.fromEntity(input).toJson(),
    );
    return _decodeRead(response, PaymentChangeGroupModel.fromJson);
  }

  @override
  Future<PaymentChangeSaveOutcomeEntity> changePayments(
    EcRequestParams params,
    PaymentChangeSaveInputEntity input, {
    String? customerPassword,
    CancelToken? cancelToken,
  }) async {
    final body = PaymentChangeSaveInputModel.fromEntity(input).toJson();
    if (customerPassword != null) body['customerPassword'] = customerPassword;

    final HttpStatusResponse? response;
    try {
      response = await _post(
        params,
        'ChangePayments',
        body,
        cancelToken: cancelToken,
      );
    } catch (error) {
      if (error is! HttpError && error != HttpError.serverError) rethrow;
      return const PaymentChangeDeliveryUnknownEntity();
    }
    if (response == null) return const PaymentChangeDeliveryUnknownEntity();

    switch (response.statusCode) {
      case 204:
        return const PaymentChangeCommittedEntity();
      case 200:
        try {
          final sale = _decodeSuccess(response, SaleMovementItemModel.fromJson);
          if (sale.id != input.movementId ||
              sale.enterpriseId != input.enterpriseId) {
            return const PaymentChangeDeliveryUnknownEntity(
              failure: _invalidResponse,
            );
          }
          return PaymentChangeCommittedEntity(sale: sale.toEntity());
        } on PaymentChangeResponseException catch (error) {
          return PaymentChangeDeliveryUnknownEntity(failure: error.failure);
        }
      case 403:
        return const PaymentChangeRejectedEntity(
          PaymentChangeFailureEntity(
            code: PaymentChangeFailureCode.accessDenied,
          ),
        );
      case 404:
        return const PaymentChangeRejectedEntity(
          PaymentChangeFailureEntity(
            code: PaymentChangeFailureCode.movementNotFound,
          ),
        );
      case 422:
        return const PaymentChangeRejectedEntity(
          PaymentChangeFailureEntity(
            code: PaymentChangeFailureCode.unsupportedPrecision,
          ),
        );
      case 409:
        return PaymentChangeConflictEntity(_decodeFailure(response.body));
      default:
        final failure = _decodeFailure(response.body);
        if (response.statusCode >= 400 && response.statusCode < 500) {
          return PaymentChangeRejectedEntity(failure);
        }
        return PaymentChangeDeliveryUnknownEntity(failure: failure);
    }
  }

  Future<HttpStatusResponse?> _post(
    EcRequestParams params,
    String action,
    Map body, {
    CancelToken? cancelToken,
  }) => _httpClient.requestWithStatus(
    url: '${params.workingUrl}/api/SaleMovements/$action',
    method: 'post',
    headers: params.toHeaders(),
    body: {...params.toMap(), ...body},
    cancelToken: cancelToken,
  );

  T _decodeRead<T>(HttpStatusResponse? response, T Function(Map) decode) {
    if (response == null) throw HttpError.serverError;
    if (response.statusCode != 200) {
      throw PaymentChangeResponseException(
        statusCode: response.statusCode,
        failure: _decodeFailure(response.body),
      );
    }
    return _decodeSuccess(response, decode);
  }

  static const _invalidResponse = PaymentChangeFailureEntity(
    code: PaymentChangeFailureCode.invalidResponse,
  );

  T _decodeSuccess<T>(HttpStatusResponse response, T Function(Map) decode) {
    try {
      return decode(jsonDecode(response.body) as Map);
    } on FormatException {
      throw PaymentChangeResponseException(
        statusCode: response.statusCode,
        failure: _invalidResponse,
      );
    } on TypeError {
      throw PaymentChangeResponseException(
        statusCode: response.statusCode,
        failure: _invalidResponse,
      );
    }
  }

  PaymentChangeFailureEntity _decodeFailure(String body) {
    try {
      return PaymentChangeFailureModel.fromJson(
        jsonDecode(body) as Map,
      ).toEntity();
    } on FormatException {
      return const PaymentChangeFailureEntity(
        code: PaymentChangeFailureCode.unknown,
      );
    } on TypeError {
      return const PaymentChangeFailureEntity(
        code: PaymentChangeFailureCode.unknown,
      );
    }
  }
}
