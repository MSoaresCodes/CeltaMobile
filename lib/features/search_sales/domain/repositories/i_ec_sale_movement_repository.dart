import 'package:celta_inventario/core/domain/entities/entities.dart';
import 'package:celta_inventario/features/search_sales/domain/entities/entities.dart';

abstract interface class IEcSaleMovementRepository {
  Future<SaleMovementEntity> search(
    EcRequestParams params,
    SaleMovementQuery query,
  );
}
