part of 'product_search_filter_entity.dart';

class ProductReceiptFilterEntity extends ProductSearchFilterEntity {
  final int documentCode;
  const ProductReceiptFilterEntity({required this.documentCode});
  @override
  List<Object?> get props => [documentCode];
}
