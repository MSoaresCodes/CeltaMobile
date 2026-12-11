import 'package:celta_inventario/features/adjust_sale_price/data/models/models.dart';

abstract class ISoapGetPriceTablesDatasource {
  Future<List<BSFPriceTableModel>> getPriceTables({
    required String workingUrl,
    required String crossIdentity,
    required int enterpriseCode,
  });
}
