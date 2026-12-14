import 'package:celta_inventario/features/search_sales/data/models/models.dart';
import 'package:celta_inventario/features/search_sales/domain/entities/entities.dart';

class SaleMovementFinalizationModel extends SaleMovementFinalizationEntity {
  const SaleMovementFinalizationModel._({
    required super.id,
    required super.value,
    required super.quantityOfPortions,
    required super.dateOfExpiration,
    required super.finalization,
  });

  factory SaleMovementFinalizationModel.fromJson(Map json) =>
      SaleMovementFinalizationModel._(
        id: json['id'] as int?,
        value: (json['value'] as num?)?.toDouble(),
        quantityOfPortions: json['quantityOfPortions'] as int?,
        dateOfExpiration: json['dateOfExpiration'] == null
            ? null
            : DateTime.parse(json['dateOfExpiration'] as String),
        finalization: json['finalization'] == null
            ? null
            : SaleMovementFinalizationFinalizationModel.fromJson(
                json['finalization'] as Map,
              ),
      );

  factory SaleMovementFinalizationModel.fromEntity(
    SaleMovementFinalizationEntity entity,
  ) => SaleMovementFinalizationModel._(
    id: entity.id,
    value: entity.value,
    quantityOfPortions: entity.quantityOfPortions,
    dateOfExpiration: entity.dateOfExpiration,
    finalization: entity.finalization == null
        ? null
        : SaleMovementFinalizationFinalizationModel.fromEntity(
            entity.finalization!,
          ),
  );

  SaleMovementFinalizationEntity toEntity() => SaleMovementFinalizationEntity(
    id: id,
    value: value,
    quantityOfPortions: quantityOfPortions,
    dateOfExpiration: dateOfExpiration,
    finalization: finalization == null
        ? null
        : (finalization as SaleMovementFinalizationFinalizationModel)
              .toEntity(),
  );

  Map toJson() => {
    'id': id,
    'value': value,
    'quantityOfPortions': quantityOfPortions,
    'dateOfExpiration': dateOfExpiration?.toIso8601String(),
    'finalization': (finalization as SaleMovementFinalizationFinalizationModel?)
        ?.toJson(),
  };
}
