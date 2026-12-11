import 'package:celta_inventario/features/adjust_sale_price/data/datasource/datasource.dart';
import 'package:celta_inventario/features/adjust_sale_price/domain/entities/entities.dart';
import 'package:celta_inventario/features/adjust_sale_price/domain/repositories/repositories.dart';

class SoapGetPriceTablesRepositoryImpl
    implements ISoapGetPriceTablesRepository {
  const SoapGetPriceTablesRepositoryImpl({required this.datasource});

  final ISoapGetPriceTablesDatasource datasource;

  @override
  Future<List<BSFPriceTableEntity>> getPriceTables({
    required String workingUrl,
    required String crossIdentity,
    required int enterpriseCode,
  }) async {
    final tables = await datasource.getPriceTables(
      workingUrl: workingUrl,
      crossIdentity: crossIdentity,
      enterpriseCode: enterpriseCode,
    );
    return List.unmodifiable(tables.map((table) => table.toEntity()));
  }
}
