import 'package:celta_inventario/features/search_sales/domain/entities/entities.dart';
import 'package:celta_inventario/features/search_sales/domain/errors/errors.dart';
import 'package:celta_inventario/features/search_sales/presentation/controllers/controllers.dart';
import 'package:celta_inventario/features/search_sales/presentation/models/models.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'payment_change_draft_controller.g.dart';

@Riverpod(dependencies: [PaymentChangeContextController])
class PaymentChangeDraftController extends _$PaymentChangeDraftController {
  @override
  PaymentChangeDraftState? build() {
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
    if (current == null) return;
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

  void editSchedule({
    DateTime? baseDate,
    PaymentChangeConditionEntity? condition,
    int? defaultMethodId,
    bool annulDefaultMethodId = false,
    List<PaymentChangePortionEntity>? portions,
  }) {
    final group = _editable?.activeGroup;
    if (group == null) return;
    _replaceGroup(
      state!.activeGroupIndex!,
      PaymentChangeGroupEntity(
        representation: group.representation,
        baseDate: baseDate ?? group.baseDate,
        dueCents: group.dueCents,
        conditionId: condition?.id ?? group.conditionId,
        composition: condition?.composition ?? group.composition,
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
        current.draft.groups[index].representation != group.representation) {
      return;
    }
    _replaceGroup(index, group);
  }

  void _replaceGroup(
    int index,
    PaymentChangeGroupEntity group, {
    bool dueAmountRecalculated = false,
  }) {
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
      groupsNeedingRecalculation: dueAmountRecalculated
          ? current.groupsNeedingRecalculation.difference({
              group.representation,
            })
          : current.groupsNeedingRecalculation,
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
                portions: group.portions,
              )
            else
              group,
        ],
      ),
    );
  }

  void applyGenerated(PaymentChangeGroupEntity generated) {
    final current = _editable;
    final group = current?.activeGroup;
    if (current == null ||
        group == null ||
        group.representation != generated.representation) {
      return;
    }
    _replaceGroup(
      state!.activeGroupIndex!,
      PaymentChangeGroupEntity(
        representation: generated.representation,
        baseDate: generated.baseDate,
        dueCents: generated.dueCents,
        conditionId: generated.conditionId,
        composition: generated.composition,
        defaultMethodId: group.defaultMethodId,
        portions: generated.portions,
      ),
      dueAmountRecalculated: true,
    );
  }
}
