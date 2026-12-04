import 'package:celta_inventario/features/validity/domain/entities/entities.dart';

class BSFValidityInsertRowModel extends BSFValidityInsertRowEntity {
  const BSFValidityInsertRowModel({
    required super.productCode,
    required super.productPackingCode,
    required super.validityDate,
    required super.quantity,
    super.observations,
  });

  factory BSFValidityInsertRowModel.fromJson(Map json) =>
      BSFValidityInsertRowModel(
        productCode: json['productCode'] as int,
        productPackingCode: json['productPackingCode'] as int,
        validityDate: DateTime.parse(json['validityDate'] as String),
        quantity: (json['quantity'] as num).toDouble(),
        observations: json['observations'] as String?,
      );

  Map toJson() => {
    'productCode': productCode,
    'productPackingCode': productPackingCode,
    'validityDate': validityDate.toIso8601String(),
    'quantity': quantity,
    'observations': ?observations,
  };

  factory BSFValidityInsertRowModel.fromEntity(
    BSFValidityInsertRowEntity entity,
  ) => entity is BSFValidityInsertRowModel
      ? entity
      : BSFValidityInsertRowModel(
          productCode: entity.productCode,
          productPackingCode: entity.productPackingCode,
          validityDate: entity.validityDate,
          quantity: entity.quantity,
          observations: entity.observations,
        );

  BSFValidityInsertRowEntity toEntity() => BSFValidityInsertRowEntity(
    productCode: productCode,
    productPackingCode: productPackingCode,
    validityDate: validityDate,
    quantity: quantity,
    observations: observations,
  );
}
