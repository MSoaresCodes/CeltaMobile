import 'package:celta_inventario/features/search_sales/data/models/models.dart';
import 'package:celta_inventario/features/search_sales/domain/entities/entities.dart';

class PaymentChangeContextModel extends PaymentChangeContextEntity {
  const PaymentChangeContextModel._blocked({
    required super.enterpriseId,
    required super.movementId,
    required super.reason,
  }) : super.blocked();

  PaymentChangeContextModel._eligible({
    required super.enterpriseId,
    required super.movementId,
    required super.revision,
    required PaymentChangeCustomerModel customer,
    required super.canChangeCustomer,
    required super.covenantId,
    required List<PaymentChangeCovenantModel> covenants,
    required super.fiscalDocumentTypeDescription,
    required super.netAmountInCents,
    required PaymentChangeAdjustmentModel? discount,
    required PaymentChangeAdjustmentModel? surcharge,
    required List<PaymentChangeGroupModel> groups,
    required List<PaymentChangeMethodModel> defaultPaymentMethods,
    required List<PaymentChangeMethodModel> installmentPaymentMethods,
    required List<PaymentChangeConditionModel> conditions,
  }) : super.eligible(
         customer: customer,
         covenants: covenants,
         discount: discount,
         surcharge: surcharge,
         groups: groups,
         defaultPaymentMethods: defaultPaymentMethods,
         installmentPaymentMethods: installmentPaymentMethods,
         conditions: conditions,
       );

  factory PaymentChangeContextModel.fromJson(Map json) {
    final enterpriseId = json['enterpriseId'] as int;
    final movementId = json['movementId'] as int;
    if (!(json['eligible'] as bool)) {
      return PaymentChangeContextModel._blocked(
        enterpriseId: enterpriseId,
        movementId: movementId,
        reason: PaymentChangeBlockReason.fromWireValue(
          json['reason'] as String,
        ),
      );
    }
    return PaymentChangeContextModel._eligible(
      enterpriseId: enterpriseId,
      movementId: movementId,
      revision: json['revision'] as String,
      customer: PaymentChangeCustomerModel.fromJson(json['customer'] as Map),
      canChangeCustomer: json['canChangeCustomer'] as bool,
      covenantId: json['covenantId'] as int?,
      covenants: (json['covenants'] as List)
          .map((item) => PaymentChangeCovenantModel.fromJson(item as Map))
          .toList(),
      fiscalDocumentTypeDescription:
          json['fiscalDocumentTypeDescription'] as String,
      netAmountInCents: json['netAmountInCents'] as int,
      discount: json['discount'] == null
          ? null
          : PaymentChangeAdjustmentModel.fromJson(json['discount'] as Map),
      surcharge: json['surcharge'] == null
          ? null
          : PaymentChangeAdjustmentModel.fromJson(json['surcharge'] as Map),
      groups: (json['groups'] as List)
          .map((item) => PaymentChangeGroupModel.fromJson(item as Map))
          .toList(),
      defaultPaymentMethods: (json['defaultPaymentMethods'] as List)
          .map((item) => PaymentChangeMethodModel.fromJson(item as Map))
          .toList(),
      installmentPaymentMethods: (json['installmentPaymentMethods'] as List)
          .map((item) => PaymentChangeMethodModel.fromJson(item as Map))
          .toList(),
      conditions: (json['conditions'] as List)
          .map((item) => PaymentChangeConditionModel.fromJson(item as Map))
          .toList(),
    );
  }

  factory PaymentChangeContextModel.fromEntity(
    PaymentChangeContextEntity entity,
  ) {
    if (!entity.eligible) {
      return PaymentChangeContextModel._blocked(
        enterpriseId: entity.enterpriseId,
        movementId: entity.movementId,
        reason: entity.reason!,
      );
    }
    return PaymentChangeContextModel._eligible(
      enterpriseId: entity.enterpriseId,
      movementId: entity.movementId,
      revision: entity.revision!,
      customer: PaymentChangeCustomerModel.fromEntity(entity.customer!),
      canChangeCustomer: entity.canChangeCustomer!,
      covenantId: entity.covenantId,
      covenants: entity.covenants
          .map(PaymentChangeCovenantModel.fromEntity)
          .toList(),
      fiscalDocumentTypeDescription: entity.fiscalDocumentTypeDescription!,
      netAmountInCents: entity.netAmountInCents!,
      discount: entity.discount == null
          ? null
          : PaymentChangeAdjustmentModel.fromEntity(entity.discount!),
      surcharge: entity.surcharge == null
          ? null
          : PaymentChangeAdjustmentModel.fromEntity(entity.surcharge!),
      groups: entity.groups.map(PaymentChangeGroupModel.fromEntity).toList(),
      defaultPaymentMethods: entity.defaultPaymentMethods
          .map(PaymentChangeMethodModel.fromEntity)
          .toList(),
      installmentPaymentMethods: entity.installmentPaymentMethods
          .map(PaymentChangeMethodModel.fromEntity)
          .toList(),
      conditions: entity.conditions
          .map(PaymentChangeConditionModel.fromEntity)
          .toList(),
    );
  }

  PaymentChangeContextEntity toEntity() {
    if (!eligible) {
      return PaymentChangeContextEntity.blocked(
        enterpriseId: enterpriseId,
        movementId: movementId,
        reason: reason!,
      );
    }
    return PaymentChangeContextEntity.eligible(
      enterpriseId: enterpriseId,
      movementId: movementId,
      revision: revision!,
      customer: (customer as PaymentChangeCustomerModel).toEntity(),
      canChangeCustomer: canChangeCustomer!,
      covenantId: covenantId,
      covenants: covenants
          .map((item) => (item as PaymentChangeCovenantModel).toEntity())
          .toList(),
      fiscalDocumentTypeDescription: fiscalDocumentTypeDescription!,
      netAmountInCents: netAmountInCents!,
      discount: (discount as PaymentChangeAdjustmentModel?)?.toEntity(),
      surcharge: (surcharge as PaymentChangeAdjustmentModel?)?.toEntity(),
      groups: groups
          .map((item) => (item as PaymentChangeGroupModel).toEntity())
          .toList(),
      defaultPaymentMethods: defaultPaymentMethods
          .map((item) => (item as PaymentChangeMethodModel).toEntity())
          .toList(),
      installmentPaymentMethods: installmentPaymentMethods
          .map((item) => (item as PaymentChangeMethodModel).toEntity())
          .toList(),
      conditions: conditions
          .map((item) => (item as PaymentChangeConditionModel).toEntity())
          .toList(),
    );
  }

  Map toJson() => {
    'enterpriseId': enterpriseId,
    'movementId': movementId,
    'eligible': eligible,
    if (eligible) ...{
      'revision': revision,
      'customer': (customer as PaymentChangeCustomerModel).toJson(),
      'canChangeCustomer': canChangeCustomer,
      if (covenantId != null) 'covenantId': covenantId,
      'covenants': covenants
          .map((item) => (item as PaymentChangeCovenantModel).toJson())
          .toList(),
      'fiscalDocumentTypeDescription': fiscalDocumentTypeDescription,
      'netAmountInCents': netAmountInCents,
      if (discount != null)
        'discount': (discount as PaymentChangeAdjustmentModel?)?.toJson(),
      if (surcharge != null)
        'surcharge': (surcharge as PaymentChangeAdjustmentModel?)?.toJson(),
      'groups': groups
          .map((item) => (item as PaymentChangeGroupModel).toJson())
          .toList(),
      'defaultPaymentMethods': defaultPaymentMethods
          .map((item) => (item as PaymentChangeMethodModel).toJson())
          .toList(),
      'installmentPaymentMethods': installmentPaymentMethods
          .map((item) => (item as PaymentChangeMethodModel).toJson())
          .toList(),
      'conditions': conditions
          .map((item) => (item as PaymentChangeConditionModel).toJson())
          .toList(),
    } else
      'reason': reason!.wireValue,
  };
}
