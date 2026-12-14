import 'package:celta_inventario/core/domain/entities/entities.dart';
import 'package:celta_inventario/features/search_sales/data/datasource/datasource.dart';
import 'package:celta_inventario/features/search_sales/domain/entities/entities.dart';
import 'package:celta_inventario/features/search_sales/domain/repositories/repositories.dart';

class EcSaleMovementRepositoryImpl implements IEcSaleMovementRepository {
  final IEcSaleMovementDatasource _datasource;

  const EcSaleMovementRepositoryImpl(this._datasource);

  @override
  Future<SaleMovementEntity> search(
    EcRequestParams params,
    SaleMovementQuery query,
  ) async {
    return (await _datasource.search(params, query)).toEntity();
  }
}
