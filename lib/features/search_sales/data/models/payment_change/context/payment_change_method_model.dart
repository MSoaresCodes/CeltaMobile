import 'package:celta_inventario/features/search_sales/domain/entities/entities.dart';

class PaymentChangeMethodModel extends PaymentChangeMethodEntity {
  const PaymentChangeMethodModel._({
    required super.id,
    required super.description,
    required super.action,
    super.formType,
  });

  factory PaymentChangeMethodModel.fromJson(Map json) =>
      PaymentChangeMethodModel._(
        id: json['id'] as int,
        description: json['description'] as String,
        action: json['action'] as String,
        formType: json['formType'] as String?,
      );

  factory PaymentChangeMethodModel.fromEntity(
    PaymentChangeMethodEntity entity,
  ) => PaymentChangeMethodModel._(
    id: entity.id,
    description: entity.description,
    action: entity.action,
    formType: entity.formType,
  );

  PaymentChangeMethodEntity toEntity() => PaymentChangeMethodEntity(
    id: id,
    description: description,
    action: action,
    formType: formType,
  );

  Map toJson() => {
    'id': id,
    'description': description,
    'action': action,
    'formType': ?formType,
  };
}
