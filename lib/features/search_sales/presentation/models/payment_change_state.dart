import 'package:celta_inventario/features/search_sales/domain/entities/entities.dart';
import 'package:equatable/equatable.dart';

class PaymentChangeState extends Equatable {
  final PaymentChangeContextEntity original;
  final PaymentChangeContextEntity context;
  final PaymentChangeSelectionEntity selection;
  final PaymentChangeDraftEntity draft;

  /// Null while choosing the customer and covenant.
  final int? activeGroupIndex;
  final PaymentChangeFailureEntity? validationFailure;
  final bool isRefreshingContext;
  final bool isSubmitting;
  final PaymentChangeSaveOutcomeEntity? outcome;

  const PaymentChangeState._({
    required this.original,
    required this.context,
    required this.selection,
    required this.draft,
    this.activeGroupIndex,
    this.validationFailure,
    this.isRefreshingContext = false,
    this.isSubmitting = false,
    this.outcome,
  });

  factory PaymentChangeState.initial(PaymentChangeContextEntity original) {
    final customer = original.customer;
    return PaymentChangeState._(
      original: original,
      context: original,
      selection: customer == null
          ? PaymentChangeSelectionEntity.original(
              enterpriseId: original.enterpriseId,
              movementId: original.movementId,
            )
          : PaymentChangeSelectionEntity.customer(
              enterpriseId: original.enterpriseId,
              movementId: original.movementId,
              customerId: customer.id,
              covenantId: original.covenantId,
            ),
      draft: PaymentChangeDraftEntity(
        discount: original.discount,
        surcharge: original.surcharge,
        groups: original.groups,
      ),
    );
  }

  PaymentChangeGroupEntity? get activeGroup {
    final index = activeGroupIndex;
    return index == null ? null : draft.groups[index];
  }

  PaymentChangeState back() {
    final index = activeGroupIndex;
    if (index == null) return this;
    return copyWith(
      activeGroupIndex: index - 1,
      annulActiveGroupIndex: index == 0,
    );
  }

  PaymentChangeState cancel() => PaymentChangeState.initial(original);

  PaymentChangeState copyWith({
    PaymentChangeContextEntity? context,
    PaymentChangeSelectionEntity? selection,
    PaymentChangeDraftEntity? draft,
    int? activeGroupIndex,
    bool annulActiveGroupIndex = false,
    PaymentChangeFailureEntity? validationFailure,
    bool annulValidationFailure = false,
    bool? isRefreshingContext,
    bool? isSubmitting,
    PaymentChangeSaveOutcomeEntity? outcome,
    bool annulOutcome = false,
  }) => PaymentChangeState._(
    original: original,
    context: context ?? this.context,
    selection: selection ?? this.selection,
    draft: draft ?? this.draft,
    activeGroupIndex: annulActiveGroupIndex
        ? null
        : activeGroupIndex ?? this.activeGroupIndex,
    validationFailure: annulValidationFailure
        ? null
        : validationFailure ?? this.validationFailure,
    isRefreshingContext: isRefreshingContext ?? this.isRefreshingContext,
    isSubmitting: isSubmitting ?? this.isSubmitting,
    outcome: annulOutcome ? null : outcome ?? this.outcome,
  );

  @override
  List<Object?> get props => [
    original,
    context,
    selection,
    draft,
    activeGroupIndex,
    validationFailure,
    isRefreshingContext,
    isSubmitting,
    outcome,
  ];
}
