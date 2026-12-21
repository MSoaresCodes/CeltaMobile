import 'package:celta_inventario/features/search_sales/domain/entities/entities.dart';

extension PaymentPortionMethods on PaymentChangePortionEntity {
  List<PaymentChangeAllocationEntity> effectiveAllocations(int? fallback) => [
    ...allocations,
    if (fallback != null && remainingCents > 0)
      PaymentChangeAllocationEntity(
        methodId: fallback,
        amountCents: remainingCents,
      ),
  ];

  int get paymentTotalCents => amountCents + changeCents + financialCreditCents;

  int get allocatedCents =>
      allocations.fold<int>(0, (sum, row) => sum + row.amountCents);

  int get remainingCents {
    final allocated = allocatedCents;
    return allocated < amountCents ? amountCents - allocated : 0;
  }

  bool get hasSplit =>
      allocations.length > 1 ||
      (allocations.isNotEmpty &&
          allocations.single.amountCents < paymentTotalCents);

  PaymentChangePortionEntity withAllocations(
    List<PaymentChangeAllocationEntity> lines, {
    int? amount,
  }) => PaymentChangePortionEntity(
    id: id,
    dueDate: dueDate,
    amountCents: amount ?? amountCents,
    changeCents: changeCents,
    financialCreditCents: financialCreditCents,
    allocations: lines,
  );

  PaymentChangePortionEntity withPaymentMethod(int methodId) =>
      withAllocations([
        PaymentChangeAllocationEntity(
          id: allocations.firstOrNull?.id ?? 0,
          methodId: methodId,
          amountCents: paymentTotalCents,
        ),
      ]);
}
