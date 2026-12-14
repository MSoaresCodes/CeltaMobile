import 'package:celta_inventario/features/search_sales/domain/entities/entities.dart';

class SaleMovementProductProductModel extends SaleMovementProductProductEntity {
  const SaleMovementProductProductModel._({
    required super.id,
    required super.plu,
    required super.name,
    required super.packingAbbreviation,
    required super.packingQuantity,
  });

  factory SaleMovementProductProductModel.fromJson(Map json) =>
      SaleMovementProductProductModel._(
        id: json['id'] as int?,
        plu: json['plu'] as String?,
        name: json['name'] as String?,
        packingAbbreviation: json['packingAbbreviation'] as String?,
        packingQuantity: (json['packingQuantity'] as num?)?.toDouble(),
      );

  factory SaleMovementProductProductModel.fromEntity(
    SaleMovementProductProductEntity entity,
  ) => SaleMovementProductProductModel._(
    id: entity.id,
    plu: entity.plu,
    name: entity.name,
    packingAbbreviation: entity.packingAbbreviation,
    packingQuantity: entity.packingQuantity,
  );

  SaleMovementProductProductEntity toEntity() =>
      SaleMovementProductProductEntity(
        id: id,
        plu: plu,
        name: name,
        packingAbbreviation: packingAbbreviation,
        packingQuantity: packingQuantity,
      );

  Map toJson() => {
    'id': id,
    'plu': plu,
    'name': name,
    'packingAbbreviation': packingAbbreviation,
    'packingQuantity': packingQuantity,
  };
}
