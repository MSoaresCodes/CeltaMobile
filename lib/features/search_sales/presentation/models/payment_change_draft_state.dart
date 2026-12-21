import 'package:celta_inventario/features/search_sales/domain/entities/entities.dart';
import 'package:celta_inventario/features/search_sales/presentation/extensions/extensions.dart';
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
