import 'package:celta_inventario/features/search_sales/domain/entities/entities.dart';

class PaymentChangeCustomerModel extends PaymentChangeCustomerEntity {
  const PaymentChangeCustomerModel._({required super.id, required super.name});

  factory PaymentChangeCustomerModel.fromJson(Map json) =>
      PaymentChangeCustomerModel._(
        id: json['id'] as int,
        name: json['name'] as String,
      );

  factory PaymentChangeCustomerModel.fromEntity(
    PaymentChangeCustomerEntity entity,
  ) => PaymentChangeCustomerModel._(id: entity.id, name: entity.name);

  PaymentChangeCustomerEntity toEntity() =>
      PaymentChangeCustomerEntity(id: id, name: name);

  Map toJson() => {'id': id, 'name': name};
}
