import 'package:celta_inventario/features/search_sales/domain/entities/entities.dart';

import 'payment_change_entity_factory.dart';

abstract final class PaymentChangeContextFactory {
  static PaymentChangeReplacementMethodEntity makeReplacementMethod(
    int id,
    String description,
  ) => PaymentChangeReplacementMethodEntity(id: id, description: description);

  static PaymentChangeReplacementMethodsEntity makeReplacementMethods({
    PaymentChangeRepresentation representation =
        PaymentChangeRepresentation.fiscal,
    List<PaymentChangeReplacementMethodEntity>? atSightMethods,
    List<PaymentChangeReplacementMethodEntity>? manualMethods,
  }) => PaymentChangeReplacementMethodsEntity(
    representation: representation,
    atSightMethods:
        atSightMethods ??
        [makeReplacementMethod(1, 'Cash'), makeReplacementMethod(5, 'PIX')],
    manualMethods:
        manualMethods ??
        [makeReplacementMethod(5, 'PIX'), makeReplacementMethod(67, 'Boleto')],
  );

  static PaymentChangeReplacementOptionsEntity makeReplacementOptions({
    int? atSightConditionId = 18,
    int? manualConditionId = 23,
    PaymentChangeBlockReason? unavailableReason,
    List<PaymentChangeReplacementMethodEntity> restricted = const [],
    List<PaymentChangeReplacementMethodsEntity> groups = const [],
  }) => PaymentChangeReplacementOptionsEntity(
    restrictedMethods: restricted,
    restrictionDescription: restricted.isEmpty ? null : "Blocked by ERP",
    atSightConditionId: atSightConditionId,
    manualConditionId: manualConditionId,
    unavailableReason: unavailableReason,
    groups: groups,
  );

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

  static PaymentChangeMethodEntity makeMethod({
    int id = 1,
    String action = 'Cash',
    String? formType,
  }) => PaymentChangeMethodEntity(
    id: id,
    description: 'Payment method',
    action: action,
    formType: formType,
  );

  static PaymentChangeConditionEntity makeCondition({
    bool isAtSight = false,
    bool internalReadSale = true,
  }) => PaymentChangeConditionEntity(
    id: 5,
    description: 'Condition',
    composition: '30',
    internalReadSale: internalReadSale,
    isAtSight: isAtSight,
  );

  static PaymentChangeContextEntity makeBlocked({
    int enterpriseId = 3,
    int movementId = 701,
    PaymentChangeBlockReason reason = PaymentChangeBlockReason.saleCancelled,
    String? saleBlockDescription,
    PaymentChangeReplacementOptionsEntity? replacementOptions,
  }) => PaymentChangeContextEntity.blocked(
    enterpriseId: enterpriseId,
    movementId: movementId,
    reason: reason,
    saleBlockDescription: saleBlockDescription,
    replacementOptions: replacementOptions,
  );

  static PaymentChangeContextEntity makeEligible({
    int netAmountInCents = 4190,
    int enterpriseId = 3,
    int movementId = 701,
    String revision = 'r7',
    int customerId = 10,
    int? covenantId = 9,
    int? discountValue = 250,
    bool canChangeCustomer = true,
    List<PaymentChangeConditionEntity>? conditions,
    List<PaymentChangeGroupEntity>? groups,
    List<PaymentChangeMethodEntity>? defaultMethods,
    List<PaymentChangeMethodEntity>? installmentMethods,
    PaymentChangeReplacementOptionsEntity? replacementOptions,
  }) => PaymentChangeContextEntity.eligible(
    enterpriseId: enterpriseId,
    movementId: movementId,
    revision: revision,
    customer: makeCustomer(id: customerId),
    canChangeCustomer: canChangeCustomer,
    covenantId: covenantId,
    covenants: [makeCovenant()],
    fiscalDocumentTypeDescription: 'Sales',
    netAmountInCents: netAmountInCents,
    discount: discountValue == null
        ? null
        : PaymentChangeEntityFactory.makeAdjustment(value: discountValue),
    surcharge: null,
    groups: groups ?? [PaymentChangeEntityFactory.makeGroup()],
    defaultPaymentMethods: defaultMethods ?? [makeMethod()],
    installmentPaymentMethods:
        installmentMethods ?? [makeMethod(), makeMethod(action: 'Check')],
    conditions: conditions ?? [makeCondition()],
    replacementOptions:
        replacementOptions ??
        makeReplacementOptions(
          groups: [
            for (final group
                in groups ?? [PaymentChangeEntityFactory.makeGroup()])
              makeReplacementMethods(representation: group.representation),
          ],
        ),
  );
}
