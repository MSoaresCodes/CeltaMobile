import 'package:celta_inventario/core/domain/contracts/contracts.dart';
import 'package:celta_inventario/core/domain/entities/entities.dart';
import 'package:celta_inventario/features/validity/data/datasource/datasource.dart';
import 'package:celta_inventario/features/validity/data/models/models.dart';
import 'package:celta_inventario/features/validity/domain/entities/entities.dart';

class EcValidityDatasource implements IEcValidityDatasource {
  final HttpClient _httpClient;

  const EcValidityDatasource(this._httpClient);

  @override
  Future<List<BSFValidityRecordModel>> search({
    required EcRequestParams params,
    required BSFValiditySearchCriteriaModel criteria,
  }) => _postRecords(params, 'Search', criteria.toJson());

  @override
  Future<List<BSFValidityRecordModel>> insertProduct({
    required EcRequestParams params,
    required BSFValidityInsertRequestModel request,
  }) => _postRecords(params, 'InsertProduct', request.toJson());

  @override
  Future<List<BSFValidityRecordModel>> update({
    required EcRequestParams params,
    required BSFValidityUpdateRequestModel request,
  }) => _postRecords(params, 'Update', request.toJson());

  @override
  Future<void> saveBatch({
    required EcRequestParams params,
    required BSFValidityBatchSaveRequestModel request,
  }) async {
    await _httpClient.request(
      url: '${params.workingUrl}/api/Validity/BatchSave',
      method: 'post',
      headers: params.toHeaders(),
      body: {...params.toMap(), ...request.toJson()},
      decodeBody: false,
    );
  }

  @override
  Future<void> deleteRecords({
    required EcRequestParams params,
    required int enterpriseCode,
    required List<int> codes,
  }) async {
    await _httpClient.request(
      url: '${params.workingUrl}/api/Validity/DeleteRecords',
      method: 'post',
      headers: params.toHeaders(),
      body: {
        ...params.toMap(),
        'enterpriseCode': enterpriseCode,
        'codes': codes,
      },
      decodeBody: false,
    );
  }

  @override
  Future<void> deleteProduct({
    required EcRequestParams params,
    required BSFValidityDeleteGroupEntity group,
  }) async {
    final url = Uri.parse('${params.workingUrl}/api/Validity/DeleteProduct')
        .replace(
          queryParameters: {
            'enterpriseCode': group.enterpriseCode.toString(),
            'productPackingCode': group.productPackingCode.toString(),
          },
        );

    await _httpClient.request(
      url: url.toString(),
      method: 'post',
      headers: params.toHeaders(),
      decodeBody: false,
    );
  }

  Future<List<BSFValidityRecordModel>> _postRecords(
    EcRequestParams params,
    String action,
    Map payload,
  ) async {
    final response =
        await _httpClient.request(
              url: '${params.workingUrl}/api/Validity/$action',
              method: 'post',
              headers: params.toHeaders(),
              body: {...params.toMap(), ...payload},
            )
            as List;

    return response
        .map((record) => BSFValidityRecordModel.fromJson(record as Map))
        .toList();
  }
}
