import 'package:celta_inventario/features/search_sales/domain/entities/entities.dart';
import 'package:equatable/equatable.dart';

class PaymentChangeContextEntity extends Equatable {
  final int enterpriseId;
  final int movementId;
  final bool eligible;
  final PaymentChangeBlockReason? reason;
  final String? saleBlockDescription;
  final String? revision;
  final PaymentChangeCustomerEntity? customer;
  final bool? canChangeCustomer;
  final int? covenantId;
  final List<PaymentChangeCovenantEntity> covenants;
  final String? fiscalDocumentTypeDescription;
  final int? netAmountInCents;
  final PaymentChangeAdjustmentEntity? discount;
  final PaymentChangeAdjustmentEntity? surcharge;
  final List<PaymentChangeGroupEntity> groups;
  final List<PaymentChangeMethodEntity> defaultPaymentMethods;
  final List<PaymentChangeMethodEntity> installmentPaymentMethods;
  final List<PaymentChangeConditionEntity> conditions;
  final PaymentChangeReplacementOptionsEntity? replacementOptions;

  const PaymentChangeContextEntity.blocked({
    required this.enterpriseId,
    required this.movementId,
    required PaymentChangeBlockReason this.reason,
    this.saleBlockDescription,
    this.replacementOptions,
  }) : eligible = false,
       revision = null,
       customer = null,
       canChangeCustomer = null,
       covenantId = null,
       covenants = const [],
       fiscalDocumentTypeDescription = null,
       netAmountInCents = null,
       discount = null,
       surcharge = null,
       groups = const [],
       defaultPaymentMethods = const [],
       installmentPaymentMethods = const [],
       conditions = const [];

  PaymentChangeContextEntity.eligible({
    required this.enterpriseId,
    required this.movementId,
    required String this.revision,
    required PaymentChangeCustomerEntity this.customer,
    required bool this.canChangeCustomer,
    required this.covenantId,
    required List<PaymentChangeCovenantEntity> covenants,
    required String this.fiscalDocumentTypeDescription,
    required int this.netAmountInCents,
    required this.discount,
    required this.surcharge,
    required List<PaymentChangeGroupEntity> groups,
    required List<PaymentChangeMethodEntity> defaultPaymentMethods,
    required List<PaymentChangeMethodEntity> installmentPaymentMethods,
    required List<PaymentChangeConditionEntity> conditions,
    required PaymentChangeReplacementOptionsEntity this.replacementOptions,
  }) : eligible = true,
       reason = null,
       saleBlockDescription = null,
       covenants = List.unmodifiable(covenants),
       groups = List.unmodifiable(groups),
       defaultPaymentMethods = List.unmodifiable(defaultPaymentMethods),
       installmentPaymentMethods = List.unmodifiable(installmentPaymentMethods),
       conditions = List.unmodifiable(conditions);

  @override
  List<Object?> get props => [
    enterpriseId,
    movementId,
    eligible,
    reason,
    saleBlockDescription,
    revision,
    customer,
    canChangeCustomer,
    covenantId,
    covenants,
    fiscalDocumentTypeDescription,
    netAmountInCents,
    discount,
    surcharge,
    groups,
    defaultPaymentMethods,
    installmentPaymentMethods,
    conditions,
    replacementOptions,
  ];
}
