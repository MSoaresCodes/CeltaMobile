import 'package:celta_inventario/features/search_sales/domain/entities/entities.dart';
import 'package:celta_inventario/features/search_sales/domain/errors/errors.dart';
import 'package:equatable/equatable.dart';

class PaymentChangeContextState extends Equatable {
  final PaymentChangeContextEntity original;
  final PaymentChangeContextEntity context;
  final PaymentChangeFailureCode? validationFailure;
  final PaymentChangeBlockReason? selectionFailure;

  const PaymentChangeContextState.initial(
    this.original, {
    this.validationFailure,
  }) : context = original,
       selectionFailure = null;

  const PaymentChangeContextState.refreshed(
    this.original,
    this.context, {
    this.selectionFailure,
  }) : validationFailure = null;

  PaymentChangeConditionEntity? get immediateCondition => context.conditions
      .where((c) => c.isAtSight && !c.internalReadSale)
      .singleOrNull;

  PaymentChangeReplacementMethodsEntity? replacementMethodsFor(
    PaymentChangeRepresentation representation,
  ) => context.replacementOptions?.groups
      .where((group) => group.representation == representation)
      .singleOrNull;

  PaymentChangeBlockReason? get replacementUnavailableReason => context.eligible
      ? context.replacementOptions?.unavailableReason
      : context.reason;

  bool get hasNewCovenant =>
      context.covenantId != null &&
      (context.covenantId != original.covenantId ||
          context.customer?.id != original.customer?.id);

  List<PaymentChangeMethodEntity> get covenantMethods => context
      .installmentPaymentMethods
      .where((method) => method.action == 'Covenant')
      .toList();

  PaymentChangeSelectionEntity get selection {
    final customer = context.customer;
    if (customer == null) {
      return PaymentChangeSelectionEntity.original(
        enterpriseId: context.enterpriseId,
        movementId: context.movementId,
      );
    }
    return PaymentChangeSelectionEntity.customer(
      enterpriseId: context.enterpriseId,
      movementId: context.movementId,
      customerId: customer.id,
      covenantId: context.covenantId,
    );
  }

  @override
  List<Object?> get props => [
    original,
    context,
    validationFailure,
    selectionFailure,
  ];
}
