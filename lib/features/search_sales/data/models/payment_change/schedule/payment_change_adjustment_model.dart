import 'package:celta_inventario/features/search_sales/domain/entities/entities.dart';

class PaymentChangeAdjustmentModel extends PaymentChangeAdjustmentEntity {
  const PaymentChangeAdjustmentModel._({
    required super.type,
    required super.value,
  });

  factory PaymentChangeAdjustmentModel.fromJson(Map json) =>
      PaymentChangeAdjustmentModel._(
        type: PaymentChangeAdjustmentType.fromWireValue(json['type']),
        value: json['value'] as int,
      );

  factory PaymentChangeAdjustmentModel.fromEntity(
    PaymentChangeAdjustmentEntity entity,
  ) => PaymentChangeAdjustmentModel._(type: entity.type, value: entity.value);

  PaymentChangeAdjustmentEntity toEntity() =>
      PaymentChangeAdjustmentEntity(type: type, value: value);

  Map toJson() => {'type': type.wireValue, 'value': value};
}
