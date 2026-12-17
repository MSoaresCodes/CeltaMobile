import 'package:celta_inventario/features/search_sales/domain/entities/entities.dart';

class PaymentChangeAllocationModel extends PaymentChangeAllocationEntity {
  const PaymentChangeAllocationModel._({
    required super.id,
    required super.methodId,
    required super.amountCents,
  });

  factory PaymentChangeAllocationModel.fromJson(Map json) =>
      PaymentChangeAllocationModel._(
        id: json['id'] as int,
        methodId: json['methodId'] as int,
        amountCents: json['amountCents'] as int,
      );

  factory PaymentChangeAllocationModel.fromEntity(
    PaymentChangeAllocationEntity entity,
  ) => PaymentChangeAllocationModel._(
    id: entity.id,
    methodId: entity.methodId,
    amountCents: entity.amountCents,
  );

  PaymentChangeAllocationEntity toEntity() => PaymentChangeAllocationEntity(
    id: id,
    methodId: methodId,
    amountCents: amountCents,
  );

  Map toJson() => {'id': id, 'methodId': methodId, 'amountCents': amountCents};
}
