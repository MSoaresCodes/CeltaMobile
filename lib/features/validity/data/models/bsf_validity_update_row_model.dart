import 'package:celta_inventario/features/validity/domain/entities/entities.dart';

class BSFValidityUpdateRowModel extends BSFValidityUpdateRowEntity {
  const BSFValidityUpdateRowModel({
    required super.code,
    required super.validityDate,
    required super.quantity,
    super.observations,
  });

  factory BSFValidityUpdateRowModel.fromJson(Map json) =>
      BSFValidityUpdateRowModel(
        code: json['code'] as int,
        validityDate: DateTime.parse(json['validityDate'] as String),
        quantity: (json['quantity'] as num).toDouble(),
        observations: json['observations'] as String?,
      );

  Map toJson() => {
    'code': code,
    'validityDate': validityDate.toIso8601String(),
    'quantity': quantity,
    'observations': ?observations,
  };

  factory BSFValidityUpdateRowModel.fromEntity(
    BSFValidityUpdateRowEntity entity,
  ) => entity is BSFValidityUpdateRowModel
      ? entity
      : BSFValidityUpdateRowModel(
          code: entity.code,
          validityDate: entity.validityDate,
          quantity: entity.quantity,
          observations: entity.observations,
        );

  BSFValidityUpdateRowEntity toEntity() => BSFValidityUpdateRowEntity(
    code: code,
    validityDate: validityDate,
    quantity: quantity,
    observations: observations,
  );
}
