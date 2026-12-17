import 'package:celta_inventario/features/search_sales/domain/entities/entities.dart';

class PaymentChangeConditionModel extends PaymentChangeConditionEntity {
  const PaymentChangeConditionModel._({
    required super.id,
    required super.description,
    required super.composition,
    required super.internalReadSale,
  });

  factory PaymentChangeConditionModel.fromJson(Map json) =>
      PaymentChangeConditionModel._(
        id: json['id'] as int,
        description: json['description'] as String,
        composition: json['composition'] as String,
        internalReadSale: json['internalReadSale'] as bool,
      );

  factory PaymentChangeConditionModel.fromEntity(
    PaymentChangeConditionEntity entity,
  ) => PaymentChangeConditionModel._(
    id: entity.id,
    description: entity.description,
    composition: entity.composition,
    internalReadSale: entity.internalReadSale,
  );

  PaymentChangeConditionEntity toEntity() => PaymentChangeConditionEntity(
    id: id,
    description: description,
    composition: composition,
    internalReadSale: internalReadSale,
  );

  Map toJson() => {
    'id': id,
    'description': description,
    'composition': composition,
    'internalReadSale': internalReadSale,
  };
}
