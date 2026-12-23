import 'package:celta_inventario/features/search_sales/domain/entities/entities.dart';

class PaymentChangeCustomerModel extends PaymentChangeCustomerEntity {
  const PaymentChangeCustomerModel._({
    required super.id,
    required super.name,
    required super.hasPassword,
  });

  factory PaymentChangeCustomerModel.fromJson(Map json) =>
      PaymentChangeCustomerModel._(
        id: json['id'] as int,
        name: json['name'] as String,
        hasPassword: json['hasPassword'] as bool?,
      );

  factory PaymentChangeCustomerModel.fromEntity(
    PaymentChangeCustomerEntity entity,
  ) => PaymentChangeCustomerModel._(
    id: entity.id,
    name: entity.name,
    hasPassword: entity.hasPassword,
  );

  PaymentChangeCustomerEntity toEntity() =>
      PaymentChangeCustomerEntity(id: id, name: name, hasPassword: hasPassword);

  Map toJson() => {
    'id': id,
    'name': name,
    if (hasPassword != null) 'hasPassword': hasPassword,
  };
}
