import 'package:celta_inventario/features/search_sales/domain/entities/entities.dart';

abstract final class PaymentChangeEntityFactory {
  static PaymentChangeAdjustmentEntity makeAdjustment({
    PaymentChangeAdjustmentType type = PaymentChangeAdjustmentType.cents,
  }) => PaymentChangeAdjustmentEntity(type: type, value: 250);

  static PaymentChangeAllocationEntity makeAllocation({int id = 41}) =>
      PaymentChangeAllocationEntity(id: id, methodId: 8, amountCents: 2190);

  static PaymentChangePortionEntity makePortion({
    List<PaymentChangeAllocationEntity>? allocations,
  }) => PaymentChangePortionEntity(
    id: 31,
    dueDate: DateTime(2026, 11, 18, 15),
    amountCents: 4190,
    changeCents: 0,
    financialCreditCents: 0,
    allocations: allocations ?? [makeAllocation()],
  );

  static PaymentChangeGroupEntity makeGroup({
    PaymentChangeRepresentation representation =
        PaymentChangeRepresentation.fiscal,
    int? defaultMethodId,
    List<PaymentChangePortionEntity>? portions,
  }) => PaymentChangeGroupEntity(
    representation: representation,
    baseDate: DateTime(2026, 11, 18),
    dueCents: 4190,
    conditionId: 5,
    composition: '30',
    defaultMethodId: defaultMethodId,
    portions: portions ?? [makePortion()],
  );

  static PaymentChangeDraftEntity makeDraft({
    required List<PaymentChangeGroupEntity> groups,
  }) => PaymentChangeDraftEntity(
    discount: makeAdjustment(),
    surcharge: null,
    groups: groups,
  );
}
