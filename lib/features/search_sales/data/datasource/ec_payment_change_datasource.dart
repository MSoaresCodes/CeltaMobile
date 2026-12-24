import 'dart:convert';

import 'package:celta_inventario/core/domain/contracts/contracts.dart';
import 'package:celta_inventario/core/domain/entities/entities.dart';
import 'package:celta_inventario/core/domain/errors/errors.dart';
import 'package:celta_inventario/features/search_sales/data/datasource/datasource.dart';
import 'package:celta_inventario/features/search_sales/data/models/models.dart';
import 'package:celta_inventario/features/search_sales/domain/entities/entities.dart';

class EcPaymentChangeDatasource implements IEcPaymentChangeDatasource {
  final HttpClient _httpClient;

  const EcPaymentChangeDatasource(this._httpClient);

  @override
  Future<PaymentChangeResponse<PaymentChangeDraftModel>> previewPayments(
    EcRequestParams params,
    PaymentChangeSaveInputEntity input,
  ) async {
    final response = await _post(
      params,
      'PreviewPayments',
      PaymentChangeSaveInputModel.fromEntity(input).toJson(),
    );
    return _decode(response, PaymentChangeDraftModel.fromJson);
  }

  @override
  Future<PaymentChangeResponse<PaymentChangeContextModel>>
  getPaymentChangeContext(
    EcRequestParams params,
    PaymentChangeSelectionEntity selection,
  ) async {
    final response = await _post(
      params,
      'GetPaymentChangeContext',
      PaymentChangeSelectionModel.fromEntity(selection).toJson(),
    );
    return _decode(response, PaymentChangeContextModel.fromJson);
  }

  @override
  Future<PaymentChangeResponse<PaymentChangeGroupModel>>
  generatePaymentInstallments(
    EcRequestParams params,
    PaymentChangeGenerationInputEntity input,
  ) async {
    final response = await _post(
      params,
      'GeneratePaymentInstallments',
      PaymentChangeGenerationInputModel.fromEntity(input).toJson(),
    );
    return _decode(response, PaymentChangeGroupModel.fromJson);
  }

  @override
  Future<PaymentChangeResponse<SaleMovementItemModel>> changePayments(
    EcRequestParams params,
    PaymentChangeSaveInputEntity input, {
    String? customerPassword,
    CancelToken? cancelToken,
  }) async {
    final body = PaymentChangeSaveInputModel.fromEntity(input).toJson();
    if (customerPassword != null) body['customerPassword'] = customerPassword;

    final response = await _post(
      params,
      'ChangePayments',
      body,
      cancelToken: cancelToken,
    );
    return _decode(response, SaleMovementItemModel.fromJson);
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

  PaymentChangeResponse<T> _decode<T>(
    HttpStatusResponse? response,
    T Function(Map) fromJson,
  ) {
    if (response == null) throw HttpError.serverError();
    final status = response.statusCode;
    T? model;
    String? code;
    String? reason;
    if (response.body.isNotEmpty) {
      try {
        final body = jsonDecode(response.body);
        if (body is Map) {
          if (status == 200) {
            model = fromJson(body);
          } else {
            if (body['code'] case final String value) code = value;
            if (body['reason'] case final String value) reason = value;
          }
        }
      } on FormatException {
        // Preserve the status even when the response is not valid JSON.
      } on TypeError {
        // The payload does not match the expected model.
      }
    }
    return (statusCode: status, model: model, code: code, reason: reason);
  }
}
