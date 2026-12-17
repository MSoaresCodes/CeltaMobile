import 'package:celta_inventario/features/search_sales/domain/entities/entities.dart';

import 'payment_change_entity_factory.dart';

abstract final class PaymentChangeOperationFactory {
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
    PaymentChangeRepresentation representation =
        PaymentChangeRepresentation.fiscal,
    int? covenantId,
    PaymentChangeAdjustmentEntity? surcharge,
    PaymentChangeAdjustmentEntity? discount,
  }) => PaymentChangeGenerationInputEntity(
    selection: makeCustomerSelection(covenantId: covenantId),
    revision: revision,
    representation: representation,
    baseDate: DateTime(2026, 11, 18, 15),
    conditionId: 5,
    discount: discount,
    surcharge: surcharge,
  );

  static PaymentChangeFailureEntity makeFailure({
    PaymentChangeFailureCode code = PaymentChangeFailureCode.invalidTotals,
    PaymentChangeBlockReason? reason,
  }) => PaymentChangeFailureEntity(code: code, reason: reason);

  static PaymentChangeSaveInputEntity makeSave({
    int? covenantId = 9,
    String revision = 'r7',
  }) => PaymentChangeSaveInputEntity(
    enterpriseId: 3,
    movementId: 701,
    customerId: 10,
    covenantId: covenantId,
    revision: revision,
    draft: PaymentChangeEntityFactory.makeDraft(
      groups: [
        PaymentChangeEntityFactory.makeGroup(),
        PaymentChangeEntityFactory.makeGroup(
          representation: PaymentChangeRepresentation.nonFiscal,
        ),
      ],
    ),
  );

  static PaymentChangeCommittedEntity makeCommitted({
    bool includeSale = false,
  }) => PaymentChangeCommittedEntity(sale: includeSale ? _sale : null);

  static PaymentChangeRejectedEntity makeRejected({
    PaymentChangeFailureCode code = PaymentChangeFailureCode.invalidTotals,
  }) => PaymentChangeRejectedEntity(makeFailure(code: code));

  static PaymentChangeConflictEntity makeConflict() =>
      PaymentChangeConflictEntity(
        makeFailure(code: PaymentChangeFailureCode.staleRevision),
      );

  static PaymentChangeDeliveryUnknownEntity makeUnknownDelivery() =>
      const PaymentChangeDeliveryUnknownEntity();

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
