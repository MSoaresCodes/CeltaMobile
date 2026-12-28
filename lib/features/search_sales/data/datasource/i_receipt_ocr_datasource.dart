import 'package:celta_inventario/features/search_sales/domain/entities/entities.dart';

abstract interface class IReceiptOcrDatasource {
  Future<String?> pick();
  Future<void> release(String path);
  Future<ReceiptReadingEntity> read(String path);
}
