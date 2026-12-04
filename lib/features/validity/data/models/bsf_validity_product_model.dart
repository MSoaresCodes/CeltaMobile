import 'package:celta_inventario/features/validity/domain/entities/entities.dart';

class BSFValidityProductModel extends BSFValidityProductEntity {
  const BSFValidityProductModel({
    required super.code,
    required super.productPackingCode,
    required super.name,
    required super.packingDescription,
  });

  factory BSFValidityProductModel.fromJson(Map json) => BSFValidityProductModel(
    code: json['code'] as int,
    productPackingCode: json['productPackingCode'] as int,
    name: json['name'] as String,
    packingDescription: json['packingDescription'] as String,
  );

  Map toJson() => {
    'code': code,
    'productPackingCode': productPackingCode,
    'name': name,
    'packingDescription': packingDescription,
  };

  factory BSFValidityProductModel.fromEntity(BSFValidityProductEntity entity) =>
      BSFValidityProductModel(
        code: entity.code,
        productPackingCode: entity.productPackingCode,
        name: entity.name,
        packingDescription: entity.packingDescription,
      );

  BSFValidityProductEntity toEntity() => BSFValidityProductEntity(
    code: code,
    productPackingCode: productPackingCode,
    name: name,
    packingDescription: packingDescription,
  );
}
