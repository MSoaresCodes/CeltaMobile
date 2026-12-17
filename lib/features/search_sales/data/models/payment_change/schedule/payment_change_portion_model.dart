import 'package:celta_inventario/features/search_sales/data/models/models.dart';
import 'package:celta_inventario/features/search_sales/domain/entities/entities.dart';

class PaymentChangePortionModel extends PaymentChangePortionEntity {
  PaymentChangePortionModel._({
    required super.id,
    required super.dueDate,
    required super.amountCents,
    required super.changeCents,
    required super.financialCreditCents,
    required List<PaymentChangeAllocationModel> allocations,
  }) : super(allocations: allocations);

  factory PaymentChangePortionModel.fromJson(Map json) =>
      PaymentChangePortionModel._(
        id: json['id'] as int,
        dueDate: decodePaymentChangeDate(json['dueDate']),
        amountCents: json['amountCents'] as int,
        changeCents: json['changeCents'] as int,
        financialCreditCents: json['financialCreditCents'] as int,
        allocations: (json['allocations'] as List)
            .map((item) => PaymentChangeAllocationModel.fromJson(item as Map))
            .toList(),
      );

  factory PaymentChangePortionModel.fromEntity(
    PaymentChangePortionEntity entity,
  ) => PaymentChangePortionModel._(
    id: entity.id,
    dueDate: entity.dueDate,
    amountCents: entity.amountCents,
    changeCents: entity.changeCents,
    financialCreditCents: entity.financialCreditCents,
    allocations: entity.allocations
        .map(PaymentChangeAllocationModel.fromEntity)
        .toList(),
  );

  PaymentChangePortionEntity toEntity() => PaymentChangePortionEntity(
    id: id,
    dueDate: dueDate,
    amountCents: amountCents,
    changeCents: changeCents,
    financialCreditCents: financialCreditCents,
    allocations: allocations
        .map((item) => (item as PaymentChangeAllocationModel).toEntity())
        .toList(),
  );

  Map toJson() => {
    'id': id,
    'dueDate': encodePaymentChangeDate(dueDate),
    'amountCents': amountCents,
    'changeCents': changeCents,
    'financialCreditCents': financialCreditCents,
    'allocations': allocations
        .map((item) => (item as PaymentChangeAllocationModel).toJson())
        .toList(),
  };
}
