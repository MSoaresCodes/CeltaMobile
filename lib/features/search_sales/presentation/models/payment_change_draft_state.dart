import 'package:celta_inventario/features/search_sales/domain/entities/entities.dart';
import 'package:celta_inventario/features/search_sales/presentation/extensions/extensions.dart';
import 'package:equatable/equatable.dart';

class PaymentChangeDraftState extends Equatable {
  final PaymentChangeDraftEntity draft;
  final PaymentChangeDraftEntity initialDraft;
  final int? activeGroupIndex;
  final String password;
  final SaleMovementQuery? detailsQuery;
  final Set<PaymentChangeRepresentation> groupsNeedingRecalculation;

  PaymentChangeDraftState({
    required this.draft,
    PaymentChangeDraftEntity? initialDraft,
    this.activeGroupIndex,
    this.password = '',
    this.detailsQuery,
    Set<PaymentChangeRepresentation> groupsNeedingRecalculation = const {},
  }) : initialDraft = initialDraft ?? draft,
       groupsNeedingRecalculation = Set.unmodifiable(
         groupsNeedingRecalculation,
       );

  bool get hasDraftChanges => draft != initialDraft;

  PaymentChangeGroupEntity? get activeGroup {
    final index = activeGroupIndex;
    return index == null ? null : draft.groups[index];
  }

  bool get totalsMatch =>
      groupsNeedingRecalculation.isEmpty &&
      draft.groups.every((group) => group.fullyPaid);

  int? get activeDueCents {
    final group = activeGroup;
    if (group == null ||
        groupsNeedingRecalculation.contains(group.representation)) {
      return null;
    }
    return group.dueCents;
  }

  PaymentChangeDraftState withGroup(int? index) => PaymentChangeDraftState(
    password: password,
    detailsQuery: detailsQuery,
    draft: draft,
    initialDraft: initialDraft,
    activeGroupIndex: index,
    groupsNeedingRecalculation: groupsNeedingRecalculation,
  );

  PaymentChangeDraftState withDraft(
    PaymentChangeDraftEntity draft, {
    Set<PaymentChangeRepresentation>? groupsNeedingRecalculation,
  }) => PaymentChangeDraftState(
    password: password,
    detailsQuery: detailsQuery,
    draft: draft,
    initialDraft: initialDraft,
    activeGroupIndex: activeGroupIndex,
    groupsNeedingRecalculation:
        groupsNeedingRecalculation ?? this.groupsNeedingRecalculation,
  );

  PaymentChangeDraftState withReviewInput({
    String? password,
    SaleMovementQuery? query,
  }) => PaymentChangeDraftState(
    draft: draft,
    initialDraft: initialDraft,
    activeGroupIndex: activeGroupIndex,
    groupsNeedingRecalculation: groupsNeedingRecalculation,
    password: password ?? this.password,
    detailsQuery: query ?? detailsQuery,
  );

  @override
  bool get stringify => false;

  @override
  List<Object?> get props => [
    draft,
    initialDraft,
    activeGroupIndex,
    password,
    detailsQuery,
    groupsNeedingRecalculation,
  ];
}
