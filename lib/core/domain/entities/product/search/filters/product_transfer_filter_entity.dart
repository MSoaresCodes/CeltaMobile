part of 'product_search_filter_entity.dart';

class ProductTransferFilterEntity extends ProductDetailsFilterEntity {
  final int originCode;
  final int destinationCode;
  final int requestTypeCode;
  const ProductTransferFilterEntity({
    required this.originCode,
    required this.destinationCode,
    required this.requestTypeCode,
  });
  @override
  List<Object?> get props => [originCode, destinationCode, requestTypeCode];
}
