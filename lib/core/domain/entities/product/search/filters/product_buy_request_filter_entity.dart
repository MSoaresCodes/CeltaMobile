part of 'product_search_filter_entity.dart';

class ProductBuyRequestFilterEntity extends ProductDetailsFilterEntity {
  final int requestTypeCode;
  final int supplierCode;
  const ProductBuyRequestFilterEntity({
    required this.requestTypeCode,
    required this.supplierCode,
  });
  @override
  List<Object?> get props => [requestTypeCode, supplierCode];
}
