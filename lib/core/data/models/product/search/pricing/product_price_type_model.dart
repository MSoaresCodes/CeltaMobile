import 'package:celta_inventario/core/domain/entities/entities.dart';

class ProductPriceTypeModel extends ProductPriceTypeEntity {
  const ProductPriceTypeModel({
    required super.priceTypeCode,
    required super.name,
    required super.allowsOffer,
    required super.salePrice,
    required super.offerPrice,
    super.minimumQuantity,
    required super.effectiveMinimumQuantity,
    super.classMinimumQuantity,
    super.suggestionPrice,
    super.minimumPrice,
    required super.isAllowedToUser,
  });
  factory ProductPriceTypeModel.fromEntity(ProductPriceTypeEntity value) =>
      ProductPriceTypeModel(
        priceTypeCode: value.priceTypeCode,
        name: value.name,
        allowsOffer: value.allowsOffer,
        salePrice: value.salePrice,
        offerPrice: value.offerPrice,
        minimumQuantity: value.minimumQuantity,
        effectiveMinimumQuantity: value.effectiveMinimumQuantity,
        classMinimumQuantity: value.classMinimumQuantity,
        suggestionPrice: value.suggestionPrice,
        minimumPrice: value.minimumPrice,
        isAllowedToUser: value.isAllowedToUser,
      );
  ProductPriceTypeEntity toEntity() => ProductPriceTypeEntity(
    priceTypeCode: priceTypeCode,
    name: name,
    allowsOffer: allowsOffer,
    salePrice: salePrice,
    offerPrice: offerPrice,
    minimumQuantity: minimumQuantity,
    effectiveMinimumQuantity: effectiveMinimumQuantity,
    classMinimumQuantity: classMinimumQuantity,
    suggestionPrice: suggestionPrice,
    minimumPrice: minimumPrice,
    isAllowedToUser: isAllowedToUser,
  );
  factory ProductPriceTypeModel.fromJson(Map json) => ProductPriceTypeModel(
    priceTypeCode: json['priceTypeCode'],
    name: json['name'],
    allowsOffer: json['allowsOffer'],
    salePrice: (json['salePrice'] as num).toDouble(),
    offerPrice: (json['offerPrice'] as num).toDouble(),
    minimumQuantity: (json['minimumQuantity'] as num?)?.toDouble(),
    effectiveMinimumQuantity: json['effectiveMinimumQuantity'],
    classMinimumQuantity: (json['classMinimumQuantity'] as num?)?.toDouble(),
    suggestionPrice: (json['suggestionPrice'] as num?)?.toDouble(),
    minimumPrice: (json['minimumPrice'] as num?)?.toDouble(),
    isAllowedToUser: json['isAllowedToUser'],
  );
  Map toJson() => {
    'priceTypeCode': priceTypeCode,
    'name': name,
    'allowsOffer': allowsOffer,
    'salePrice': salePrice,
    'offerPrice': offerPrice,
    'minimumQuantity': ?minimumQuantity,
    'effectiveMinimumQuantity': effectiveMinimumQuantity,
    'classMinimumQuantity': ?classMinimumQuantity,
    'suggestionPrice': ?suggestionPrice,
    'minimumPrice': ?minimumPrice,
    'isAllowedToUser': isAllowedToUser,
  };
}
