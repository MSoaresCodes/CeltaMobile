import 'package:celta_inventario/features/search_sales/domain/entities/entities.dart';

class SaleMovementFinalizationFinalizationModel
    extends SaleMovementFinalizationFinalizationEntity {
  const SaleMovementFinalizationFinalizationModel._({
    required super.id,
    required super.name,
  });

  factory SaleMovementFinalizationFinalizationModel.fromJson(Map json) =>
      SaleMovementFinalizationFinalizationModel._(
        id: json['id'] as int?,
        name: json['name'] as String?,
      );

  factory SaleMovementFinalizationFinalizationModel.fromEntity(
    SaleMovementFinalizationFinalizationEntity entity,
  ) => SaleMovementFinalizationFinalizationModel._(
    id: entity.id,
    name: entity.name,
  );

  SaleMovementFinalizationFinalizationEntity toEntity() =>
      SaleMovementFinalizationFinalizationEntity(id: id, name: name);

  Map toJson() => {'id': id, 'name': name};
}
