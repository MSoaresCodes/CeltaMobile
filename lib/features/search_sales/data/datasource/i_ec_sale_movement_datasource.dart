import 'package:celta_inventario/core/domain/entities/entities.dart';
import 'package:celta_inventario/features/search_sales/data/models/models.dart';
import 'package:celta_inventario/features/search_sales/domain/entities/entities.dart';

abstract interface class IEcSaleMovementDatasource {
  Future<SaleMovementModel> search(
    EcRequestParams params,
    SaleMovementQuery query,
  );
}
