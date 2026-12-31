import 'package:equatable/equatable.dart';

class ProductCompetingPricesEntity extends Equatable {
  final int researchOfPriceCode;
  final int concurrentCode;
  final double? priceRetail;
  final double? offerRetail;
  final double? priceWhole;
  final double? offerWhole;
  final double? priceECommerce;
  final double? offerECommerce;
  const ProductCompetingPricesEntity({
    required this.researchOfPriceCode,
    required this.concurrentCode,
    this.priceRetail,
    this.offerRetail,
    this.priceWhole,
    this.offerWhole,
    this.priceECommerce,
    this.offerECommerce,
  });
  @override
  List<Object?> get props => [
    researchOfPriceCode,
    concurrentCode,
    priceRetail,
    offerRetail,
    priceWhole,
    offerWhole,
    priceECommerce,
    offerECommerce,
  ];
}
