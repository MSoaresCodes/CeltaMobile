import 'package:celta_inventario/features/search_sales/domain/entities/entities.dart';

import 'payment_change_entity_factory.dart';

abstract final class PaymentChangeContextFactory {
  static PaymentChangeCustomerEntity makeCustomer({int id = 10}) =>
      PaymentChangeCustomerEntity(id: id, name: 'Customer');

  static PaymentChangeInstallmentLimitEntity makeInstallmentLimit({
    int maximum = 3,
  }) => PaymentChangeInstallmentLimitEntity(aboveCents: 2000, maximum: maximum);

  static PaymentChangeCovenantEntity makeCovenant({
    List<PaymentChangeInstallmentLimitEntity>? limits,
  }) => PaymentChangeCovenantEntity(
    id: 9,
    name: 'Covenant',
    installmentLimits: limits ?? [makeInstallmentLimit()],
  );

  static PaymentChangeMethodEntity makeMethod({String action = 'Cash'}) =>
      PaymentChangeMethodEntity(
        id: 1,
        description: 'Payment method',
        action: action,
      );

  static PaymentChangeConditionEntity makeCondition({
    bool internalReadSale = true,
  }) => PaymentChangeConditionEntity(
    id: 5,
    description: 'Condition',
    composition: '30',
    internalReadSale: internalReadSale,
  );

  static PaymentChangeContextEntity makeBlocked({
    int enterpriseId = 3,
    int movementId = 701,
    PaymentChangeBlockReason reason = PaymentChangeBlockReason.saleCancelled,
  }) => PaymentChangeContextEntity.blocked(
    enterpriseId: enterpriseId,
    movementId: movementId,
    reason: reason,
  );

  static PaymentChangeContextEntity makeEligible({
    int enterpriseId = 3,
    int movementId = 701,
    String revision = 'r7',
    int customerId = 10,
    int? covenantId = 9,
    bool canChangeCustomer = true,
    List<PaymentChangeConditionEntity>? conditions,
    List<PaymentChangeGroupEntity>? groups,
    List<PaymentChangeMethodEntity>? defaultMethods,
  }) => PaymentChangeContextEntity.eligible(
    enterpriseId: enterpriseId,
    movementId: movementId,
    revision: revision,
    customer: makeCustomer(id: customerId),
    canChangeCustomer: canChangeCustomer,
    covenantId: covenantId,
    covenants: [makeCovenant()],
    fiscalDocumentTypeDescription: 'Sales',
    netAmountInCents: 4190,
    discount: PaymentChangeEntityFactory.makeAdjustment(),
    surcharge: null,
    groups: groups ?? [PaymentChangeEntityFactory.makeGroup()],
    defaultPaymentMethods: defaultMethods ?? [makeMethod()],
    installmentPaymentMethods: [
      makeMethod(),
      makeMethod(action: 'Check'),
    ],
    conditions: conditions ?? [makeCondition()],
  );
}
