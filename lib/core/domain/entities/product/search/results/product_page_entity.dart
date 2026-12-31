import 'package:celta_inventario/core/domain/entities/entities.dart';
import 'package:equatable/equatable.dart';

class ProductPageEntity extends Equatable {
  final int actualPage;
  final int recordsByPage;
  final bool hasMore;
  final int? totalRecords;
  final ProductSearchPermissionsEntity? permissions;
  final List<ProductSummaryEntity> collection;
  const ProductPageEntity({
    required this.actualPage,
    required this.recordsByPage,
    required this.hasMore,
    required this.totalRecords,
    required this.permissions,
    required this.collection,
  });
  @override
  List<Object?> get props => [
    actualPage,
    recordsByPage,
    hasMore,
    totalRecords,
    permissions,
    collection,
  ];
}
