import 'package:equatable/equatable.dart';

class ProductPricesEntity extends Equatable {
  final double? retailPracticedPrice;
  final double? retailSalePrice;
  final double? retailOfferPrice;
  final double? retailSuggestionPrice;
  final double? retailMinimumPrice;
  final double? wholePracticedPrice;
  final double? wholeSalePrice;
  final double? wholeOfferPrice;
  final double? wholeSuggestionPrice;
  final double? wholeMinimumPrice;
  final double? eCommercePracticedPrice;
  final double? eCommerceSalePrice;
  final double? eCommerceOfferPrice;
  final double? eCommerceSuggestionPrice;
  final double? eCommerceMinimumPrice;
  final double? minimumWholeQuantity;
  const ProductPricesEntity({
    this.retailPracticedPrice,
    this.retailSalePrice,
    this.retailOfferPrice,
    this.retailSuggestionPrice,
    this.retailMinimumPrice,
    this.wholePracticedPrice,
    this.wholeSalePrice,
    this.wholeOfferPrice,
    this.wholeSuggestionPrice,
    this.wholeMinimumPrice,
    this.eCommercePracticedPrice,
    this.eCommerceSalePrice,
    this.eCommerceOfferPrice,
    this.eCommerceSuggestionPrice,
    this.eCommerceMinimumPrice,
    this.minimumWholeQuantity,
  });
  @override
  List<Object?> get props => [
    retailPracticedPrice,
    retailSalePrice,
    retailOfferPrice,
    retailSuggestionPrice,
    retailMinimumPrice,
    wholePracticedPrice,
    wholeSalePrice,
    wholeOfferPrice,
    wholeSuggestionPrice,
    wholeMinimumPrice,
    eCommercePracticedPrice,
    eCommerceSalePrice,
    eCommerceOfferPrice,
    eCommerceSuggestionPrice,
    eCommerceMinimumPrice,
    minimumWholeQuantity,
  ];
}
