import 'package:equatable/equatable.dart';

class ProductPriceTypeEntity extends Equatable {
  final int priceTypeCode;
  final String name;
  final bool allowsOffer;
  final double salePrice;
  final double offerPrice;
  final double? minimumQuantity;
  final int effectiveMinimumQuantity;
  final double? classMinimumQuantity;
  final double? suggestionPrice;
  final double? minimumPrice;
  final bool isAllowedToUser;
  const ProductPriceTypeEntity({
    required this.priceTypeCode,
    required this.name,
    required this.allowsOffer,
    required this.salePrice,
    required this.offerPrice,
    this.minimumQuantity,
    required this.effectiveMinimumQuantity,
    this.classMinimumQuantity,
    this.suggestionPrice,
    this.minimumPrice,
    required this.isAllowedToUser,
  });
  @override
  List<Object?> get props => [
    priceTypeCode,
    name,
    allowsOffer,
    salePrice,
    offerPrice,
    minimumQuantity,
    effectiveMinimumQuantity,
    classMinimumQuantity,
    suggestionPrice,
    minimumPrice,
    isAllowedToUser,
  ];
}
