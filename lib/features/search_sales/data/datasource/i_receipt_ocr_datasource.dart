import 'package:celta_inventario/features/search_sales/domain/entities/entities.dart';

abstract interface class IReceiptOcrDatasource {
  Future<ReceiptReadingEntity> read(String path);
}
