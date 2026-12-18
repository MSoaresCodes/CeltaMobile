import 'package:celta_inventario/features/search_sales/domain/entities/entities.dart';
import 'package:equatable/equatable.dart';

class PaymentChangeDraftState extends Equatable {
  final PaymentChangeDraftEntity draft;
  final int? activeGroupIndex;
  final Set<PaymentChangeRepresentation> groupsNeedingRecalculation;

  PaymentChangeDraftState({
    required this.draft,
    this.activeGroupIndex,
    Set<PaymentChangeRepresentation> groupsNeedingRecalculation = const {},
  }) : groupsNeedingRecalculation = Set.unmodifiable(
         groupsNeedingRecalculation,
       );

  PaymentChangeGroupEntity? get activeGroup {
    final index = activeGroupIndex;
    return index == null ? null : draft.groups[index];
  }

  bool get totalsMatch =>
      groupsNeedingRecalculation.isEmpty &&
      draft.groups.every((group) => group.amountMatches);

  int? get activeDueCents {
    final group = activeGroup;
    if (group == null ||
        groupsNeedingRecalculation.contains(group.representation)) {
      return null;
    }
    return group.dueCents;
  }

  int? availableForPortion(PaymentChangePortionEntity? editing) {
    final due = activeDueCents;
    if (due == null) return null;
    return due - activeGroup!.enteredCents + (editing?.amountCents ?? 0);
  }

  PaymentChangeDraftState withGroup(int? index) => PaymentChangeDraftState(
    draft: draft,
    activeGroupIndex: index,
    groupsNeedingRecalculation: groupsNeedingRecalculation,
  );

  @override
  List<Object?> get props => [
    draft,
    activeGroupIndex,
    groupsNeedingRecalculation,
  ];
}

extension PaymentGroupTotals on PaymentChangeGroupEntity {
  bool get amountMatches => portions.isNotEmpty && enteredCents == dueCents;

  int get enteredCents =>
      portions.fold<int>(0, (sum, item) => sum + item.amountCents);
}
