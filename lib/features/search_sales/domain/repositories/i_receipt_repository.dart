import 'package:celta_inventario/features/search_sales/domain/entities/entities.dart';

abstract interface class IReceiptRepository {
  Future<String?> pick();
  Future<ReceiptReadingEntity> read(String path);
  Future<void> release(String path);
}
