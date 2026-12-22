import 'package:celta_inventario/features/search_sales/domain/entities/entities.dart';

class PaymentChangeReplacementMethodModel
    extends PaymentChangeReplacementMethodEntity {
  const PaymentChangeReplacementMethodModel._({
    required super.id,
    required super.description,
  });

  factory PaymentChangeReplacementMethodModel.fromJson(Map json) =>
      PaymentChangeReplacementMethodModel._(
        id: json['id'] as int,
        description: json['description'] as String,
      );

  factory PaymentChangeReplacementMethodModel.fromEntity(
    PaymentChangeReplacementMethodEntity entity,
  ) => PaymentChangeReplacementMethodModel._(
    id: entity.id,
    description: entity.description,
  );

  PaymentChangeReplacementMethodEntity toEntity() =>
      PaymentChangeReplacementMethodEntity(id: id, description: description);

  Map toJson() => {'id': id, 'description': description};
}
