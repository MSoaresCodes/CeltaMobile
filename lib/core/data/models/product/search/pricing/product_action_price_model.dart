import 'package:celta_inventario/core/domain/entities/entities.dart';

class ProductActionPriceModel extends ProductActionPriceEntity {
  const ProductActionPriceModel({
    required super.priceTypeCode,
    required super.name,
    required super.allowsOffer,
    required super.salePrice,
    required super.offerPrice,
    super.minimumQuantity,
    required super.effectiveMinimumQuantity,
    super.classMinimumQuantity,
  });
  factory ProductActionPriceModel.fromEntity(ProductActionPriceEntity value) =>
      ProductActionPriceModel(
        priceTypeCode: value.priceTypeCode,
        name: value.name,
        allowsOffer: value.allowsOffer,
        salePrice: value.salePrice,
        offerPrice: value.offerPrice,
        minimumQuantity: value.minimumQuantity,
        effectiveMinimumQuantity: value.effectiveMinimumQuantity,
        classMinimumQuantity: value.classMinimumQuantity,
      );
  ProductActionPriceEntity toEntity() => ProductActionPriceEntity(
    priceTypeCode: priceTypeCode,
    name: name,
    allowsOffer: allowsOffer,
    salePrice: salePrice,
    offerPrice: offerPrice,
    minimumQuantity: minimumQuantity,
    effectiveMinimumQuantity: effectiveMinimumQuantity,
    classMinimumQuantity: classMinimumQuantity,
  );
  factory ProductActionPriceModel.fromJson(Map json) => ProductActionPriceModel(
    priceTypeCode: json['priceTypeCode'],
    name: json['name'],
    allowsOffer: json['allowsOffer'],
    salePrice: (json['salePrice'] as num).toDouble(),
    offerPrice: (json['offerPrice'] as num).toDouble(),
    minimumQuantity: (json['minimumQuantity'] as num?)?.toDouble(),
    effectiveMinimumQuantity: json['effectiveMinimumQuantity'],
    classMinimumQuantity: (json['classMinimumQuantity'] as num?)?.toDouble(),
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
  };
}
