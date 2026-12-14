import 'package:celta_inventario/features/search_sales/domain/entities/entities.dart';

class SaleMovementSellerModel extends SaleMovementSellerEntity {
  const SaleMovementSellerModel._({
    required super.id,
    required super.personalizedCode,
    required super.name,
  });

  factory SaleMovementSellerModel.fromJson(Map json) =>
      SaleMovementSellerModel._(
        id: json['id'] as int?,
        personalizedCode: json['personalizedCode'] as String?,
        name: json['name'] as String?,
      );

  factory SaleMovementSellerModel.fromEntity(SaleMovementSellerEntity entity) =>
      SaleMovementSellerModel._(
        id: entity.id,
        personalizedCode: entity.personalizedCode,
        name: entity.name,
      );

  SaleMovementSellerEntity toEntity() => SaleMovementSellerEntity(
    id: id,
    personalizedCode: personalizedCode,
    name: name,
  );

  Map toJson() => {
    'id': id,
    'personalizedCode': personalizedCode,
    'name': name,
  };
}
