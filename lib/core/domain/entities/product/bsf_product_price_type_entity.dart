import 'package:celta_inventario/core/domain/entities/product/product.dart';
import 'package:equatable/equatable.dart';

class BSFProductPriceTypeEntity extends Equatable {
  final int priceTypeCode;
  final String name;
  final bool allowsOffer;
  final double salePrice;
  final double offerPrice;
  final double? suggestionPrice;
  final double? minimumPrice;
  final double? minimumQuantity;
  final double effectiveMinimumQuantity;
  final double? classMinimumQuantity;
  final bool isAllowedToUser;

  const BSFProductPriceTypeEntity({
    required this.priceTypeCode,
    required this.name,
    required this.allowsOffer,
    required this.salePrice,
    required this.offerPrice,
    this.suggestionPrice,
    this.minimumPrice,
    required this.minimumQuantity,
    required this.effectiveMinimumQuantity,
    required this.classMinimumQuantity,
    required this.isAllowedToUser,
  });

  BSFInternalPriceType? get internalType =>
      BSFInternalPriceType.fromCode(priceTypeCode);

  @override
  List<Object?> get props => [
    priceTypeCode,
    name,
    allowsOffer,
    salePrice,
    offerPrice,
    suggestionPrice,
    minimumPrice,
    minimumQuantity,
    effectiveMinimumQuantity,
    classMinimumQuantity,
    isAllowedToUser,
  ];
}
