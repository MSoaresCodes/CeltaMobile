import 'package:equatable/equatable.dart';

class ProductMarginsEntity extends Equatable {
  final double? retailMargin;
  final double? retailOfferMargin;
  final double? retailMinimumMargin;
  final double? wholeMargin;
  final double? wholeOfferMargin;
  final double? wholeMinimumMargin;
  final double? eCommerceMargin;
  final double? eCommerceOfferMargin;
  final double? eCommerceMinimumMargin;
  const ProductMarginsEntity({
    this.retailMargin,
    this.retailOfferMargin,
    this.retailMinimumMargin,
    this.wholeMargin,
    this.wholeOfferMargin,
    this.wholeMinimumMargin,
    this.eCommerceMargin,
    this.eCommerceOfferMargin,
    this.eCommerceMinimumMargin,
  });
  @override
  List<Object?> get props => [
    retailMargin,
    retailOfferMargin,
    retailMinimumMargin,
    wholeMargin,
    wholeOfferMargin,
    wholeMinimumMargin,
    eCommerceMargin,
    eCommerceOfferMargin,
    eCommerceMinimumMargin,
  ];
}
