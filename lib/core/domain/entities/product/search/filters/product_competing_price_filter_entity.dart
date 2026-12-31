part of 'product_search_filter_entity.dart';

class ProductCompetingPriceFilterEntity extends ProductSearchFilterEntity {
  final int researchOfPriceCode;
  final int concurrentCode;
  final bool onlyAssociated;
  final SearchProductCompetingPriceType informedPrices;
  const ProductCompetingPriceFilterEntity({
    required this.researchOfPriceCode,
    required this.concurrentCode,
    required this.onlyAssociated,
    required this.informedPrices,
  });
  @override
  List<Object?> get props => [
    researchOfPriceCode,
    concurrentCode,
    onlyAssociated,
    informedPrices,
  ];
}
