import 'package:celta_inventario/features/search_sales/domain/entities/entities.dart';

class PaymentChangeInstallmentLimitModel
    extends PaymentChangeInstallmentLimitEntity {
  const PaymentChangeInstallmentLimitModel._({
    required super.aboveCents,
    required super.maximum,
  });

  factory PaymentChangeInstallmentLimitModel.fromJson(Map json) =>
      PaymentChangeInstallmentLimitModel._(
        aboveCents: json['aboveCents'] as int,
        maximum: json['maximum'] as int,
      );

  factory PaymentChangeInstallmentLimitModel.fromEntity(
    PaymentChangeInstallmentLimitEntity entity,
  ) => PaymentChangeInstallmentLimitModel._(
    aboveCents: entity.aboveCents,
    maximum: entity.maximum,
  );

  PaymentChangeInstallmentLimitEntity toEntity() =>
      PaymentChangeInstallmentLimitEntity(
        aboveCents: aboveCents,
        maximum: maximum,
      );

  Map toJson() => {'aboveCents': aboveCents, 'maximum': maximum};
}
