import 'package:celta_inventario/features/search_sales/domain/entities/entities.dart';
import 'package:equatable/equatable.dart';

class PaymentChangePortionEntity extends Equatable {
  final int id;
  final DateTime dueDate;
  final int amountCents;
  final int changeCents;
  final int financialCreditCents;
  final List<PaymentChangeAllocationEntity> allocations;

  PaymentChangePortionEntity({
    required this.id,
    required DateTime dueDate,
    required this.amountCents,
    required this.changeCents,
    required this.financialCreditCents,
    required List<PaymentChangeAllocationEntity> allocations,
  }) : dueDate = DateTime.utc(dueDate.year, dueDate.month, dueDate.day),
       allocations = List.unmodifiable(allocations);

  @override
  List<Object?> get props => [
    id,
    dueDate,
    amountCents,
    changeCents,
    financialCreditCents,
    allocations,
  ];
}
