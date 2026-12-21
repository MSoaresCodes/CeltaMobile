import 'package:celta_inventario/features/search_sales/domain/entities/entities.dart';
import 'package:celta_inventario/features/search_sales/domain/errors/errors.dart';
import 'package:celta_inventario/features/search_sales/presentation/controllers/controllers.dart';
import 'package:celta_inventario/features/search_sales/presentation/models/models.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'payment_change_draft_controller.g.dart';

@Riverpod(dependencies: [PaymentChangeContextController])
class PaymentChangeDraftController extends _$PaymentChangeDraftController {
  PaymentChangeDraftEntity? _beforeCovenant;
  PaymentChangeDraftEntity? _afterCovenant;
  int? _appliedMethod;

  @override
  PaymentChangeDraftState? build() {
    _beforeCovenant = _afterCovenant = null;
    _appliedMethod = null;
    final original = ref.watch(
      paymentChangeContextControllerProvider.select(
        (s) => switch (s.error) {
          PaymentChangeFailureCode(stopsEditing: true) => null,
          _ => s.value?.original,
        },
      ),
    );
    if (original == null || !original.eligible) return null;
    return PaymentChangeDraftState(
      draft: PaymentChangeDraftEntity(
        discount: original.discount,
        surcharge: original.surcharge,
        groups: original.groups,
      ),
    );
  }

  PaymentChangeDraftState? get _editable {
    final session = ref.read(paymentChangeContextControllerProvider);
    if (session.isLoading || session.asData?.value.context.eligible != true) {
      return null;
    }
    return state;
  }

  void startPayments({int? covenantMethodId}) {
    final current = _editable;
    if (current == null || current.draft.groups.isEmpty) return;
    final session = ref
        .read(paymentChangeContextControllerProvider)
        .requireValue;
    final methods = session.covenantMethods;
    final method = session.hasNewCovenant
        ? covenantMethodId ?? methods.singleOrNull?.id
        : null;
    if (session.hasNewCovenant && !methods.any((m) => m.id == method)) return;
    if (_appliedMethod == method) {
      openGroup(0);
      return;
    }

    // Undo only untouched automatic assignments when returning to the customer step.
    final draft = current.draft;
    final previous = PaymentChangeDraftEntity(
      discount: draft.discount,
      surcharge: draft.surcharge,
      groups: [
        for (final (index, group) in draft.groups.indexed)
          if (group == _afterCovenant?.groups[index])
            _beforeCovenant!.groups[index]
          else
            group,
      ],
    );
    final updated = method == null
        ? previous
        : PaymentChangeDraftEntity(
            discount: previous.discount,
            surcharge: previous.surcharge,
            groups: [
              for (final group in previous.groups)
                PaymentChangeGroupEntity(
                  representation: group.representation,
                  baseDate: group.baseDate,
                  dueCents: group.dueCents,
                  conditionId: group.conditionId,
                  composition: group.composition,
                  defaultMethodId: group.hasSplitUsingDefault
                      ? group.defaultMethodId
                      : null,
                  portions: [
                    for (final row in group.portions)
                      if (group.portions.length > 1 && row.hasSplit)
                        row
                      else
                        row.withPaymentMethod(method),
                  ],
                ),
            ],
          );
    _beforeCovenant = previous;
    _afterCovenant = updated;
    _appliedMethod = method;
    state = PaymentChangeDraftState(
      activeGroupIndex: 0,
      draft: updated,
      groupsNeedingRecalculation: current.groupsNeedingRecalculation,
    );
  }

  void openGroup(int? index) {
    final current = _editable;
    if (current == null) return;
    if (index != null) RangeError.checkValidIndex(index, current.draft.groups);
    state = current.withGroup(index);
  }

  void cancel() {
    ref.read(paymentChangeContextControllerProvider.notifier).resetSelection();
    ref.invalidateSelf();
  }

  void updateDiscountOrSurcharge({
    PaymentChangeAdjustmentEntity? discount,
    PaymentChangeAdjustmentEntity? surcharge,
    bool removeDiscount = false,
    bool removeSurcharge = false,
  }) {
    final current = _editable;
    if (current == null ||
        current.draft.groups.any((g) => g.portions.length != 1)) {
      return;
    }
    final draft = current.draft;
    final original = ref
        .read(paymentChangeContextControllerProvider)
        .requireValue
        .original;
    // Commerce treats null as keeping the persisted adjustment.
    const zero = PaymentChangeAdjustmentEntity(
      type: PaymentChangeAdjustmentType.cents,
      value: 0,
    );
    discount = removeDiscount
        ? ((original.discount?.value ?? 0) == 0 ? original.discount : zero)
        : discount ?? draft.discount;
    surcharge = removeSurcharge
        ? ((original.surcharge?.value ?? 0) == 0 ? original.surcharge : zero)
        : surcharge ?? draft.surcharge;
    if (draft.discount == discount && draft.surcharge == surcharge) return;
    state = PaymentChangeDraftState(
      activeGroupIndex: current.activeGroupIndex,
      draft: PaymentChangeDraftEntity(
        discount: discount,
        surcharge: surcharge,
        groups: draft.groups,
      ),
      groupsNeedingRecalculation: draft.groups
          .map((group) => group.representation)
          .toSet(),
    );
    if (discount == original.discount && surcharge == original.surcharge) {
      applyDueAmounts({
        for (final group in original.groups)
          group.representation: group.dueCents,
      });
    }
  }

  void updateAllocations(
    int position,
    List<PaymentChangeAllocationEntity> lines,
  ) {
    final group = _editable?.activeGroup;
    if (group == null) return;
    final rows = _explicitAllocations(group);
    rows[position] = rows[position].withAllocations(lines);
    editSchedule(annulDefaultMethodId: true, portions: rows);
  }

  List<PaymentChangePortionEntity> _explicitAllocations(
    PaymentChangeGroupEntity group,
  ) => [
    for (final row in group.portions)
      if (group.defaultMethodId != null && row.remainingCents > 0)
        row.withAllocations(row.effectiveAllocations(group.defaultMethodId))
      else
        row,
  ];

  void removeInstallment(int position) {
    final current = _editable;
    final group = current?.activeGroup;
    if (current == null || group == null || group.portions.length <= 1) return;
    final row = group.portions[position];
    if (row.changeCents != 0 || row.financialCreditCents != 0) return;
    final rows = _explicitAllocations(group)..removeAt(position);
    // Keep the removed balance open for entry without increasing any payment.
    final first = rows.first;
    rows[0] = first.withAllocations(
      first.allocations,
      amount: first.amountCents + row.amountCents,
    );
    final session = ref
        .read(paymentChangeContextControllerProvider)
        .requireValue;
    final immediate = rows.length == 1 && first.dueDate == group.baseDate
        ? session.immediateCondition
        : null;
    final condition =
        immediate ??
        session.context.conditions.where((c) => c.internalReadSale).firstOrNull;
    _replaceGroup(
      current.activeGroupIndex!,
      PaymentChangeGroupEntity(
        representation: group.representation,
        baseDate: group.baseDate,
        dueCents: group.dueCents,
        conditionId: condition?.id ?? group.conditionId,
        composition: condition?.composition ?? group.composition,
        defaultMethodId: null,
        portions: rows,
      ),
    );
  }

  void editSchedule({
    int? defaultMethodId,
    bool annulDefaultMethodId = false,
    List<PaymentChangePortionEntity>? portions,
  }) {
    final group = _editable?.activeGroup;
    if (group == null) return;
    replaceGroup(
      state!.activeGroupIndex!,
      PaymentChangeGroupEntity(
        representation: group.representation,
        baseDate: group.baseDate,
        dueCents: group.dueCents,
        conditionId: group.conditionId,
        composition: group.composition,
        defaultMethodId: annulDefaultMethodId
            ? null
            : defaultMethodId ?? group.defaultMethodId,
        portions: portions ?? group.portions,
      ),
    );
  }

  void replaceGroup(int index, PaymentChangeGroupEntity group) {
    final current = _editable;
    if (current == null ||
        current.draft.groups[index].representation != group.representation ||
        !current.draft.groups[index].allowsManualEdit(group)) {
      return;
    }
    _replaceGroup(index, group);
  }

  void applyImmediatePayment() {
    final current = _editable;
    final group = current?.activeGroup;
    if (current == null ||
        group == null ||
        group.portions.isEmpty ||
        (group.portions.length == 1 &&
            group.portions.single.dueDate == group.baseDate)) {
      return;
    }
    final condition = ref
        .read(paymentChangeContextControllerProvider)
        .requireValue
        .immediateCondition;
    if (condition == null) return;
    _replaceGroup(
      current.activeGroupIndex!,
      PaymentChangeGroupEntity(
        representation: group.representation,
        baseDate: group.baseDate,
        dueCents: group.dueCents,
        conditionId: condition.id,
        composition: condition.composition,
        defaultMethodId: null,
        portions: [
          PaymentChangePortionEntity(
            dueDate: group.baseDate,
            amountCents: group.dueCents,
            changeCents: 0,
            financialCreditCents: 0,
            allocations: const [],
          ),
        ],
      ),
    );
  }

  void _replaceGroup(int index, PaymentChangeGroupEntity group) {
    final current = state!;
    final draft = current.draft;
    final groups = draft.groups.toList()..[index] = group;
    state = PaymentChangeDraftState(
      activeGroupIndex: current.activeGroupIndex,
      draft: PaymentChangeDraftEntity(
        discount: draft.discount,
        surcharge: draft.surcharge,
        groups: groups,
      ),
      groupsNeedingRecalculation: current.groupsNeedingRecalculation,
    );
  }

  void applyDueAmounts(Map<PaymentChangeRepresentation, int> amounts) {
    final current = _editable;
    if (current == null ||
        !current.groupsNeedingRecalculation.every(amounts.containsKey)) {
      return;
    }
    final draft = current.draft;
    state = PaymentChangeDraftState(
      activeGroupIndex: current.activeGroupIndex,
      draft: PaymentChangeDraftEntity(
        discount: draft.discount,
        surcharge: draft.surcharge,
        groups: [
          for (final group in draft.groups)
            if (current.groupsNeedingRecalculation.contains(
              group.representation,
            ))
              PaymentChangeGroupEntity(
                representation: group.representation,
                baseDate: group.baseDate,
                dueCents: amounts[group.representation]!,
                conditionId: group.conditionId,
                composition: group.composition,
                defaultMethodId: group.defaultMethodId,
                portions: [
                  for (final row in group.portions)
                    if (group.portions.length == 1)
                      row.withAllocations(
                        row.allocations,
                        amount: amounts[group.representation]!,
                      )
                    else
                      row,
                ],
              )
            else
              group,
        ],
      ),
    );
  }
}
