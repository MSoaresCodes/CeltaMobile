import 'package:celta_inventario/core/domain/entities/entities.dart';
import 'package:celta_inventario/features/validity/data/datasource/datasource.dart';
import 'package:celta_inventario/features/validity/data/models/models.dart';
import 'package:celta_inventario/features/validity/domain/entities/entities.dart';
import 'package:celta_inventario/features/validity/domain/repository/repository.dart';

class EcValidityRepositoryImpl implements IEcValidityRepository {
  final IEcValidityDatasource _datasource;

  const EcValidityRepositoryImpl(this._datasource);

  @override
  Future<List<BSFValidityRecordEntity>> search({
    required EcRequestParams params,
    required BSFValiditySearchCriteriaEntity criteria,
  }) async {
    final records = await _datasource.search(
      params: params,
      criteria: BSFValiditySearchCriteriaModel.fromEntity(criteria),
    );
    return records.map((e) => e.toEntity()).toList();
  }

  @override
  Future<List<BSFValidityRecordEntity>> insertProduct({
    required EcRequestParams params,
    required BSFValidityInsertRequestEntity request,
  }) async {
    final records = await _datasource.insertProduct(
      params: params,
      request: BSFValidityInsertRequestModel.fromEntity(request),
    );
    return records.map((e) => e.toEntity()).toList();
  }

  @override
  Future<List<BSFValidityRecordEntity>> update({
    required EcRequestParams params,
    required BSFValidityUpdateRequestEntity request,
  }) async {
    final records = await _datasource.update(
      params: params,
      request: BSFValidityUpdateRequestModel.fromEntity(request),
    );
    return records.map((e) => e.toEntity()).toList();
  }

  @override
  Future<void> saveBatch({
    required EcRequestParams params,
    required BSFValidityBatchSaveRequestEntity request,
  }) => _datasource.saveBatch(
    params: params,
    request: BSFValidityBatchSaveRequestModel.fromEntity(request),
  );

  @override
  Future<void> deleteRecords({
    required EcRequestParams params,
    required int enterpriseCode,
    required List<int> codes,
  }) => _datasource.deleteRecords(
    params: params,
    enterpriseCode: enterpriseCode,
    codes: codes,
  );

  @override
  Future<void> deleteProduct({
    required EcRequestParams params,
    required BSFValidityDeleteGroupEntity group,
  }) => _datasource.deleteProduct(params: params, group: group);
}
