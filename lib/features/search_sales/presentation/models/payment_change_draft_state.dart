import 'package:celta_inventario/features/search_sales/domain/entities/entities.dart';
import 'package:celta_inventario/features/search_sales/presentation/models/models.dart';
import 'package:equatable/equatable.dart';

enum PaymentDraftStep { customer, installments, payments, review }

enum PaymentGroupPosition {
  first,
  second;

  int get code => index;
}

class PaymentChangeDraftState extends Equatable {
  final PaymentDraftStep step;
  final Set<PaymentChangeRepresentation> generatedGroups;
  final PaymentChangeDraftEntity draft;
  final PaymentChangeDraftEntity initialDraft;
  final PaymentGroupPosition? activePosition;
  final String password;
  final SaleMovementQuery? detailsQuery;
  final Set<PaymentChangeRepresentation> groupsNeedingRecalculation;

  PaymentChangeDraftState({
    required this.draft,
    this.step = PaymentDraftStep.customer,
    Set<PaymentChangeRepresentation> generatedGroups = const {},
    PaymentChangeDraftEntity? initialDraft,
    this.activePosition,
    this.password = '',
    this.detailsQuery,
    Set<PaymentChangeRepresentation> groupsNeedingRecalculation = const {},
  }) : initialDraft = initialDraft ?? draft,
       generatedGroups = Set.unmodifiable(generatedGroups),
       groupsNeedingRecalculation = Set.unmodifiable(
         groupsNeedingRecalculation,
       );

  bool get hasDraftChanges => draft != initialDraft;

  PaymentChangeGroupEntity? get activeGroup {
    final index = activePosition?.code;
    return index == null ? null : draft.groups[index];
  }

  bool get canAllocate =>
      step == PaymentDraftStep.payments &&
      generatedGroups.contains(activeGroup?.representation) &&
      activeDueCents != null;

  PaymentGroupPosition? get resumablePosition {
    if (groupsNeedingRecalculation.isNotEmpty) return null;
    final position = activePosition ?? PaymentGroupPosition.first;
    if (position.code >= draft.groups.length ||
        !generatedGroups.contains(draft.groups[position.code].representation)) {
      return null;
    }
    return position;
  }

  bool canResumeReview(PaymentChangeContextState? session) {
    final position = resumablePosition;
    if (position == null) return false;
    return withGroup(
      position,
      step: PaymentDraftStep.payments,
    ).readyForReview(session);
  }

  bool get schedulesReady =>
      step != PaymentDraftStep.installments &&
      draft.groups.isNotEmpty &&
      groupsNeedingRecalculation.isEmpty &&
      draft.groups.every((g) => generatedGroups.contains(g.representation));

  bool get totalsMatch =>
      groupsNeedingRecalculation.isEmpty &&
      draft.groups.every((group) => group.fullyPaid);

  bool readyForReview(PaymentChangeContextState? session) =>
      session != null &&
      session.startConditionId != null &&
      session.context.customer != null &&
      session.original.revision != null &&
      canAllocate &&
      schedulesReady &&
      totalsMatch &&
      draft.groups.length == session.original.groups.length &&
      session.original.groups.every(
        (group) => generatedGroups.contains(group.representation),
      );

  int? get activeDueCents {
    final group = activeGroup;
    if (group == null ||
        groupsNeedingRecalculation.contains(group.representation)) {
      return null;
    }
    return group.dueCents;
  }

  PaymentChangeDraftState withGroup(
    PaymentGroupPosition? position, {
    PaymentDraftStep? step,
  }) => PaymentChangeDraftState(
    step: step ?? this.step,
    generatedGroups: generatedGroups,
    password: password,
    detailsQuery: detailsQuery,
    draft: draft,
    initialDraft: initialDraft,
    activePosition: position,
    groupsNeedingRecalculation: groupsNeedingRecalculation,
  );

  PaymentChangeDraftState withDraft(
    PaymentChangeDraftEntity draft, {
    Set<PaymentChangeRepresentation>? generatedGroups,
    Set<PaymentChangeRepresentation>? groupsNeedingRecalculation,
  }) => PaymentChangeDraftState(
    step: step,
    generatedGroups: generatedGroups ?? this.generatedGroups,
    password: password,
    detailsQuery: detailsQuery,
    draft: draft,
    initialDraft: initialDraft,
    activePosition: activePosition,
    groupsNeedingRecalculation:
        groupsNeedingRecalculation ?? this.groupsNeedingRecalculation,
  );

  PaymentChangeDraftState withReviewInput({
    String? password,
    SaleMovementQuery? query,
  }) => PaymentChangeDraftState(
    step: step,
    generatedGroups: generatedGroups,
    draft: draft,
    initialDraft: initialDraft,
    activePosition: activePosition,
    groupsNeedingRecalculation: groupsNeedingRecalculation,
    password: password ?? this.password,
    detailsQuery: query ?? detailsQuery,
  );

  @override
  bool get stringify => false;

  @override
  List<Object?> get props => [
    step,
    generatedGroups,
    draft,
    initialDraft,
    activePosition,
    password,
    detailsQuery,
    groupsNeedingRecalculation,
  ];
}
