import 'package:celta_inventario/core/domain/entities/entities.dart';

class BSFProductPriceTypeModel extends BSFProductPriceTypeEntity {
  const BSFProductPriceTypeModel({
    required super.priceTypeCode,
    required super.name,
    required super.allowsOffer,
    required super.salePrice,
    required super.offerPrice,
    required super.minimumQuantity,
    required super.effectiveMinimumQuantity,
    required super.classMinimumQuantity,
    required super.isAllowedToUser,
  });

  factory BSFProductPriceTypeModel.fromJson(Map json) =>
      BSFProductPriceTypeModel(
        priceTypeCode: json['PriceTypeCode'] as int,
        name: json['Name'] as String,
        allowsOffer: json['AllowsOffer'] as bool,
        salePrice: (json['SalePrice'] as num).toDouble(),
        offerPrice: (json['OfferPrice'] as num).toDouble(),
        minimumQuantity: (json['MinimumQuantity'] as num?)?.toDouble(),
        effectiveMinimumQuantity: (json['EffectiveMinimumQuantity'] as num)
            .toDouble(),
        classMinimumQuantity: (json['ClassMinimumQuantity'] as num?)
            ?.toDouble(),
        isAllowedToUser: json['IsAllowedToUser'] as bool,
      );

  Map toJson() => {
    'PriceTypeCode': priceTypeCode,
    'Name': name,
    'AllowsOffer': allowsOffer,
    'SalePrice': salePrice,
    'OfferPrice': offerPrice,
    'MinimumQuantity': minimumQuantity,
    'EffectiveMinimumQuantity': effectiveMinimumQuantity,
    'ClassMinimumQuantity': classMinimumQuantity,
    'IsAllowedToUser': isAllowedToUser,
  };

  factory BSFProductPriceTypeModel.fromEntity(
    BSFProductPriceTypeEntity entity,
  ) => BSFProductPriceTypeModel(
    priceTypeCode: entity.priceTypeCode,
    name: entity.name,
    allowsOffer: entity.allowsOffer,
    salePrice: entity.salePrice,
    offerPrice: entity.offerPrice,
    minimumQuantity: entity.minimumQuantity,
    effectiveMinimumQuantity: entity.effectiveMinimumQuantity,
    classMinimumQuantity: entity.classMinimumQuantity,
    isAllowedToUser: entity.isAllowedToUser,
  );

  BSFProductPriceTypeEntity toEntity() => BSFProductPriceTypeEntity(
    priceTypeCode: priceTypeCode,
    name: name,
    allowsOffer: allowsOffer,
    salePrice: salePrice,
    offerPrice: offerPrice,
    minimumQuantity: minimumQuantity,
    effectiveMinimumQuantity: effectiveMinimumQuantity,
    classMinimumQuantity: classMinimumQuantity,
    isAllowedToUser: isAllowedToUser,
  );
}
