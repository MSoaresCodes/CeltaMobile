import 'package:celta_inventario/features/search_sales/domain/entities/entities.dart';
import 'package:celta_inventario/features/search_sales/domain/errors/errors.dart';
import 'package:celta_inventario/features/search_sales/presentation/extensions/extensions.dart';
import 'package:equatable/equatable.dart';

class PaymentChangeContextState extends Equatable {
  final PaymentChangeContextEntity original;
  final PaymentChangeContextEntity context;
  final PaymentChangeFailureCode? validationFailure;
  final PaymentChangeContextEntity? rejectedSelection;
  PaymentChangeBlockReason? get selectionFailure => rejectedSelection?.reason;

  const PaymentChangeContextState.initial(
    this.original, {
    this.validationFailure,
  }) : context = original,
       rejectedSelection = null;

  const PaymentChangeContextState.refreshed(
    this.original,
    this.context, {
    this.rejectedSelection,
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

  int? get startConditionId =>
      context.eligible &&
          replacementUnavailableReason == null &&
          original.groups.isNotEmpty
      ? context.replacementOptions?.atSightConditionId
      : null;

  List<PaymentChangeReplacementMethodEntity> eligibleMethodsFor(
    PaymentChangeGroupEntity group,
  ) {
    final options = context.replacementOptions;
    final methods = replacementMethodsFor(group.representation);
    if (options == null || methods == null) return const [];
    if (group.conditionId == options.atSightConditionId) {
      return methods.atSightMethods;
    }
    if (group.conditionId == options.manualConditionId) {
      return methods.manualMethods;
    }
    return const [];
  }

  bool hasIneligibleAllocations(PaymentChangeGroupEntity group) {
    final eligibleIds = {
      for (final method in eligibleMethodsFor(group)) method.id,
    };
    return group.portions.any(
      (row) => row
          .effectiveAllocations(group.defaultMethodId)
          .any((allocation) => !eligibleIds.contains(allocation.methodId)),
    );
  }

  PaymentChangeSaveInputEntity getSaveInput(PaymentChangeDraftEntity draft) =>
      PaymentChangeSaveInputEntity(
        enterpriseId: context.enterpriseId,
        movementId: context.movementId,
        customerId: context.customer!.id,
        covenantId: context.covenantId,
        revision: original.revision!,
        draft: draft,
      );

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
    rejectedSelection,
  ];
}
