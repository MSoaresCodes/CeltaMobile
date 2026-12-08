import 'package:celta_inventario/core/domain/entities/entities.dart';
import 'package:celta_inventario/features/validity/data/models/models.dart';
import 'package:celta_inventario/features/validity/domain/entities/entities.dart';

abstract interface class IEcValidityDatasource {
  Future<List<BSFValidityRecordModel>> search({
    required EcRequestParams params,
    required BSFValiditySearchCriteriaModel criteria,
  });

  Future<List<BSFValidityRecordModel>> insertProduct({
    required EcRequestParams params,
    required BSFValidityInsertRequestModel request,
  });

  Future<List<BSFValidityRecordModel>> update({
    required EcRequestParams params,
    required BSFValidityUpdateRequestModel request,
  });

  Future<void> saveBatch({
    required EcRequestParams params,
    required BSFValidityBatchSaveRequestModel request,
  });

  Future<void> deleteRecords({
    required EcRequestParams params,
    required int enterpriseCode,
    required List<int> codes,
  });

  Future<void> deleteProduct({
    required EcRequestParams params,
    required BSFValidityDeleteGroupEntity group,
  });
}
