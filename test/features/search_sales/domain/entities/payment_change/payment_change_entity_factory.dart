import 'package:celta_inventario/features/search_sales/domain/entities/entities.dart';

abstract final class PaymentChangeEntityFactory {
  static PaymentChangeAdjustmentEntity makeAdjustment({
    PaymentChangeAdjustmentType type = PaymentChangeAdjustmentType.cents,
  }) => PaymentChangeAdjustmentEntity(type: type, value: 250);

  static PaymentChangeAllocationEntity makeAllocation({
    int id = 41,
    int amountCents = 2190,
  }) => PaymentChangeAllocationEntity(
    id: id,
    methodId: 8,
    amountCents: amountCents,
  );

  static PaymentChangePortionEntity makePortion({
    List<PaymentChangeAllocationEntity>? allocations,
    int changeCents = 0,
    int financialCreditCents = 0,
  }) => PaymentChangePortionEntity(
    id: 31,
    dueDate: DateTime(2026, 11, 18, 15),
    amountCents: 4190,
    changeCents: changeCents,
    financialCreditCents: financialCreditCents,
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
