part of 'product_search_filter_entity.dart';

class ProductInventoryFilterEntity extends ProductSearchFilterEntity {
  final int processCode;
  final int countingCode;
  const ProductInventoryFilterEntity({
    required this.processCode,
    required this.countingCode,
  });
  @override
  List<Object?> get props => [processCode, countingCode];
}
