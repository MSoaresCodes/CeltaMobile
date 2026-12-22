import 'package:celta_inventario/features/search_sales/domain/entities/entities.dart';

import 'payment_change_entity_factory.dart';

abstract final class PaymentChangeOperationFactory {
  static PaymentChangeReplacementScheduleEntity makeReplacementSchedule({
    int count = 1,
    DateTime? firstDueDate,
    int? intervalDays,
  }) => PaymentChangeReplacementScheduleEntity(
    count: count,
    firstDueDate: firstDueDate ?? DateTime(2026, 12, 16, 15),
    intervalDays: intervalDays,
  );

  static PaymentChangeSelectionEntity makeOriginalSelection({
    int enterpriseId = 3,
    int movementId = 701,
  }) => PaymentChangeSelectionEntity.original(
    enterpriseId: enterpriseId,
    movementId: movementId,
  );

  static PaymentChangeSelectionEntity makeCustomerSelection({
    int customerId = 10,
    int? covenantId,
  }) => PaymentChangeSelectionEntity.customer(
    enterpriseId: 3,
    movementId: 701,
    customerId: customerId,
    covenantId: covenantId,
  );

  static PaymentChangeGenerationInputEntity makeGeneration({
    String revision = 'r7',
    int conditionId = 5,
    PaymentChangeRepresentation representation =
        PaymentChangeRepresentation.fiscal,
    int? covenantId,
    bool amountOnly = false,
    PaymentChangeReplacementScheduleEntity? replacementSchedule,
    PaymentChangeAdjustmentEntity? surcharge,
    PaymentChangeAdjustmentEntity? discount,
  }) => PaymentChangeGenerationInputEntity(
    selection: makeCustomerSelection(covenantId: covenantId),
    revision: revision,
    representation: representation,
    baseDate: DateTime(2026, 11, 18, 15),
    conditionId: conditionId,
    amountOnly: amountOnly,
    replacementSchedule: replacementSchedule,
    discount: discount,
    surcharge: surcharge,
  );

  static PaymentChangeSaveInputEntity makeSave({
    bool fullyAllocated = false,
    int allocationId = 41,
    int? covenantId = 9,
    String revision = 'r7',
    PaymentChangeDraftEntity? draft,
  }) => PaymentChangeSaveInputEntity(
    enterpriseId: 3,
    movementId: 701,
    customerId: 10,
    covenantId: covenantId,
    revision: revision,
    draft:
        draft ??
        PaymentChangeEntityFactory.makeDraft(
          groups: [
            for (final type in [
              PaymentChangeRepresentation.fiscal,
              PaymentChangeRepresentation.nonFiscal,
            ])
              PaymentChangeEntityFactory.makeGroup(
                representation: type,
                portions: fullyAllocated
                    ? [
                        PaymentChangeEntityFactory.makePortion(
                          allocations: [
                            PaymentChangeEntityFactory.makeAllocation(
                              id: allocationId,
                              amountCents: 4190,
                            ),
                          ],
                        ),
                      ]
                    : null,
              ),
          ],
        ),
  );

  static SaleMovementItemEntity makeUpdatedSale() => _sale;

  static const _sale = SaleMovementItemEntity(
    id: 701,
    enterpriseId: 3,
    fiscalNoteTypeId: null,
    sellerId: null,
    documentNumber: null,
    cashierNumber: null,
    motiveCancellation: null,
    userCancellation: null,
    dateHourOfBilling: null,
    dateHourOfCancellation: null,
    totalLiquid: null,
    isCancelled: false,
    fiscalNoteType: null,
    customer: null,
    seller: null,
    products: null,
    paymentFinalizations: null,
  );
}
