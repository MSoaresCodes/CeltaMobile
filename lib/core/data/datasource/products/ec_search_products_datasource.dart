import 'dart:convert';

import 'package:celta_inventario/core/data/datasource/products/products.dart';
import 'package:celta_inventario/core/data/models/models.dart';
import 'package:celta_inventario/core/domain/contracts/contracts.dart';
import 'package:celta_inventario/core/domain/entities/entities.dart';
import 'package:celta_inventario/core/domain/errors/errors.dart';

class EcSearchProductsDatasource implements IEcSearchProductsDatasource {
  final HttpClient httpClient;
  EcSearchProductsDatasource(this.httpClient);

  Future<Map> _post(
    EcRequestParams params,
    String operation,
    Map body,
    CancelToken? cancelToken,
  ) async {
    final response = await httpClient.request(
      url: '${params.workingUrl}/api/Products/$operation',
      method: 'post',
      headers: params.toHeaders(),
      body: {...params.toMap(), ...body},
      cancelToken: cancelToken,
    );
    final value = response is String ? jsonDecode(response) : response;
    if (value is! Map) {
      throw BsError.localized(CoreFailure.invalidResponseStructure);
    }
    return value;
  }

  @override
  Future<ProductPageModel> search({
    required EcRequestParams params,
    required ProductSearchParams searchParams,
    CancelToken? cancelToken,
  }) async {
    final json = await _post(
      params,
      'search',
      ProductSearchRequest.search(searchParams),
      cancelToken,
    );
    return ProductPageModel.fromJson(json);
  }

  @override
  Future<ProductDetailsModel> loadDetails({
    required EcRequestParams params,
    required ProductDetailsParams detailsParams,
    CancelToken? cancelToken,
  }) async {
    final body = ProductSearchRequest.details(detailsParams);
    return ProductDetailsModel.fromJson(
      await _post(params, 'details', body, cancelToken),
    );
  }
}
