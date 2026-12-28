import 'package:celta_inventario/features/search_sales/data/datasource/datasource.dart';
import 'package:celta_inventario/features/search_sales/domain/entities/entities.dart';
import 'package:celta_inventario/features/search_sales/domain/repositories/repositories.dart';

class ReceiptRepositoryImpl implements IReceiptRepository {
  const ReceiptRepositoryImpl(this._source);
  final IReceiptOcrDatasource _source;

  @override
  Future<String?> pick() => _source.pick();

  @override
  Future<ReceiptReadingEntity> read(String path) => _source.read(path);

  @override
  Future<void> release(String path) => _source.release(path);
}
