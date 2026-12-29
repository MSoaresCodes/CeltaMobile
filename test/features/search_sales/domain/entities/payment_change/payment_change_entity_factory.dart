import 'package:celta_inventario/features/search_sales/domain/entities/entities.dart';

abstract final class PaymentChangeEntityFactory {
  static PaymentChangePortionEntity makeNewPortion() =>
      PaymentChangePortionEntity(
        dueDate: DateTime(2026, 11, 18),
        amountCents: 4190,
        changeCents: 0,
        financialCreditCents: 0,
        allocations: const [
          PaymentChangeAllocationEntity(methodId: 8, amountCents: 4190),
        ],
      );

  static PaymentChangeAdjustmentEntity makeAdjustment({
    int value = 250,
    PaymentChangeAdjustmentType type = PaymentChangeAdjustmentType.cents,
  }) => PaymentChangeAdjustmentEntity(type: type, value: value);

  static PaymentChangeAllocationEntity makeAllocation({
    int id = 41,
    int methodId = 8,
    String? methodDescription,
    int amountCents = 2190,
  }) => PaymentChangeAllocationEntity(
    id: id,
    methodId: methodId,
    methodDescription: methodDescription,
    amountCents: amountCents,
  );

  static PaymentChangePortionEntity makePortion({
    int id = 31,
    DateTime? dueDate,
    int amountCents = 4190,
    List<PaymentChangeAllocationEntity>? allocations,
    int changeCents = 0,
    int financialCreditCents = 0,
  }) => PaymentChangePortionEntity(
    id: id,
    dueDate: dueDate ?? DateTime(2026, 11, 18, 15),
    amountCents: amountCents,
    changeCents: changeCents,
    financialCreditCents: financialCreditCents,
    allocations: allocations ?? [makeAllocation()],
  );

  static PaymentChangeGroupEntity makeGroup({
    int conditionId = 5,
    int dueCents = 4190,
    DateTime? baseDate,
    PaymentChangeRepresentation representation =
        PaymentChangeRepresentation.fiscal,
    int? defaultMethodId,
    List<PaymentChangePortionEntity>? portions,
  }) => PaymentChangeGroupEntity(
    representation: representation,
    baseDate: baseDate ?? DateTime(2026, 11, 18),
    dueCents: dueCents,
    conditionId: conditionId,
    composition: '30',
    defaultMethodId: defaultMethodId,
    portions: portions ?? [makePortion()],
  );

  static PaymentChangeDraftEntity makeDraft({
    required List<PaymentChangeGroupEntity> groups,
    PaymentChangeAdjustmentEntity? surcharge,
  }) => PaymentChangeDraftEntity(
    discount: makeAdjustment(),
    surcharge: surcharge,
    groups: groups,
  );
}
