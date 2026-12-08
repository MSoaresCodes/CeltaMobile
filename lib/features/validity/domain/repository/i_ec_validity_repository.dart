import 'package:celta_inventario/core/domain/entities/entities.dart';
import 'package:celta_inventario/features/validity/domain/entities/entities.dart';

abstract interface class IEcValidityRepository {
  Future<List<BSFValidityRecordEntity>> search({
    required EcRequestParams params,
    required BSFValiditySearchCriteriaEntity criteria,
  });

  Future<List<BSFValidityRecordEntity>> insertProduct({
    required EcRequestParams params,
    required BSFValidityInsertRequestEntity request,
  });

  Future<List<BSFValidityRecordEntity>> update({
    required EcRequestParams params,
    required BSFValidityUpdateRequestEntity request,
  });

  Future<void> saveBatch({
    required EcRequestParams params,
    required BSFValidityBatchSaveRequestEntity request,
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
