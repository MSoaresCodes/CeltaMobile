import 'package:celta_inventario/features/adjust_sale_price/domain/entities/entities.dart';

abstract class ISoapGetPriceTablesRepository {
  Future<List<BSFPriceTableEntity>> getPriceTables({
    required String workingUrl,
    required String crossIdentity,
    required int enterpriseCode,
  });
}
