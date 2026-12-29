import 'package:celta_inventario/core/presentation/controllers/enterprises/enterprises.dart';
import 'package:celta_inventario/features/search_sales/domain/entities/entities.dart';
import 'package:celta_inventario/features/search_sales/domain/errors/errors.dart';
import 'package:celta_inventario/features/search_sales/presentation/controllers/controllers.dart';
import 'package:celta_inventario/features/search_sales/presentation/models/models.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'payment_change_draft_controller.g.dart';

@Riverpod(dependencies: [PaymentChangeContextController])
class PaymentChangeDraftController extends _$PaymentChangeDraftController {
  PaymentChangeDraftController({this.detailsQuery});

  final SaleMovementQuery? detailsQuery;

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
    ref.listen(paymentChangeContextControllerProvider, (p, n) {
      final current = state;
      if (current == null) return;
      if (n.value == null || p?.value?.selection == n.value?.selection) {
        if (current.step == PaymentDraftStep.review) {
          goBackTo(.payments);
        }
        return;
      }
      state = current
          .withDraft(current.draft, generatedGroups: const {})
          .withReviewInput(password: '')
          .withGroup(
            current.activePosition,
            step: current.activePosition == null ? .customer : .installments,
          );
    });
    final options = original?.replacementOptions;
    final conditionId = options?.atSightConditionId;
    if (original == null ||
        !original.eligible ||
        options?.unavailableReason != null ||
        conditionId == null) {
      return null;
    }
    return _newDraft(original, conditionId);
  }

  void updateReviewInput({String? password, SaleMovementQuery? query}) {
    final current = state;
    if (current != null) {
      state = current.withReviewInput(password: password, query: query);
    }
  }

  PaymentChangeDraftState _newDraft(
    PaymentChangeContextEntity original,
    int conditionId,
  ) {
    return PaymentChangeDraftState(
      detailsQuery: detailsQuery,
      draft: PaymentChangeDraftEntity(
        discount: original.discount,
        surcharge: original.surcharge,
        groups: [
          for (final group in original.groups)
            PaymentChangeGroupEntity(
              representation: group.representation,
              baseDate: group.baseDate,
              dueCents: group.dueCents,
              conditionId: conditionId,
              composition: null,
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
        ],
      ),
    );
  }

  PaymentChangeDraftState? get _editable {
    final session = ref.read(paymentChangeContextControllerProvider);
    if (session.isLoading ||
        session.asData?.value.context.eligible != true ||
        session.asData?.value.replacementUnavailableReason != null) {
      return null;
    }
    return state;
  }

  void startPayments() {
    final session = ref.read(paymentChangeContextControllerProvider);
    final selection = session.asData?.value;
    final conditionId = selection?.startConditionId;
    if (session.isLoading || selection == null || conditionId == null) {
      return;
    }
    final current = state ?? _newDraft(selection.original, conditionId);
    state = current.withGroup(.first, step: .installments);
  }

  void openGroup(PaymentGroupPosition? position) {
    final current = _editable;
    if (current == null) return;
    if (position != null) {
      RangeError.checkValidIndex(position.code, current.draft.groups);
    }
    state = current.withGroup(
      position,
      step: position == null
          ? PaymentDraftStep.customer
          : current.generatedGroups.contains(
              current.draft.groups[position.code].representation,
            )
          ? PaymentDraftStep.payments
          : PaymentDraftStep.installments,
    );
  }

  void openReview() {
    final current = _editable;
    if (current == null || !current.canAllocate) return;
    state = current.withGroup(current.activePosition, step: .review);
  }

  void goBackTo(PaymentDraftStep target) {
    final current = state;
    if (current == null || target.index >= current.step.index) return;
    state = current.withGroup(
      target == PaymentDraftStep.customer ? null : current.activePosition,
      step: target,
    );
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
    state = current.withDraft(
      PaymentChangeDraftEntity(
        discount: discount,
        surcharge: surcharge,
        groups: draft.groups,
      ),
      generatedGroups: const {},
      groupsNeedingRecalculation: draft.groups
          .map((group) => group.representation)
          .toSet(),
    );
    if (current.activePosition != null) {
      state = state!.withGroup(current.activePosition, step: .installments);
    }
    if (discount == original.discount && surcharge == original.surcharge) {
      applyDueAmounts({
        for (final group in original.groups)
          group.representation: group.dueCents,
      });
    }
  }

  ReceiptSuggestion applyReceipt(
    ReceiptReadingEntity receipt, {
    required PaymentChangeContextEntity original,
  }) {
    final session = ref
        .read(paymentChangeContextControllerProvider)
        .asData
        ?.value;
    final current = _editable;
    if (session == null ||
        current == null ||
        session.validationFailure != null) {
      return const ReceiptSuggestion(.unavailable);
    }
    if (!identical(original, session.original) ||
        !identical(original, session.context)) {
      return const ReceiptSuggestion(.staleContext);
    }
    final cnpj = ref
        .read(enterprisesStateControllerProvider())
        .asData
        ?.value
        .where((enterprise) => enterprise.Code == original.enterpriseId)
        .singleOrNull
        ?.CnpjNumber;

    final rejected = receipt.rejectionFor(
      original,
      DateTime.now(),
      enterpriseCnpj: cnpj,
    );
    if (rejected != null) return ReceiptSuggestion(rejected);
    final options = original.replacementOptions!;
    final ids = receipt.matchingMethodIds(original);
    final restrictedIds = options.restrictedMethods.map((m) => m.id).toSet();
    final hasRestriction = ids.any(restrictedIds.contains);
    ids.removeAll(restrictedIds);
    final group = current.activeGroup;
    final eligible = group == null
        ? <PaymentChangeReplacementMethodEntity>[]
        : session
              .eligibleMethodsFor(group)
              .where((m) => ids.contains(m.id))
              .toList();
    // A brand in a display name can narrow suggestions, never authorize an allocation.
    final brand = receipt.cardBrand;
    final candidates = brand == null
        ? eligible
        : eligible
              .where(
                (method) =>
                    ReceiptCardBrand.detect(method.description) == brand,
              )
              .toList();

    ReceiptSuggestion result(
      ReceiptResolution resolution, {
      int? remaining,
      PaymentChangeAllocationEntity? preselection,
    }) => ReceiptSuggestion(
      resolution,
      target: resolution == ReceiptResolution.selectMethod
          ? group?.portions.singleOrNull
          : null,
      preselection: preselection,
      candidates: List.unmodifiable(candidates),
      restrictionDescription: !hasRestriction
          ? null
          : options.restrictionDescription,
      recipientUnverified: !receipt.canCompareRecipient(cnpj),
      remainingCents: remaining,
    );

    if (!current.canAllocate || !current.schedulesReady || group == null) {
      return result(.manualSchedule);
    }
    if (current.draft.groups.length != 1 ||
        group.portions.length != 1 ||
        current.draft.discount != original.discount ||
        current.draft.surcharge != original.surcharge) {
      return result(.manualAllocation);
    }
    if (candidates.isEmpty) {
      return result(hasRestriction ? .restricted : .noMatch);
    }
    final row = group.portions.single;
    final amount = receipt.amountCents!;
    if (group.defaultMethodId != null ||
        row.allocations.isNotEmpty ||
        row.remainingCents != original.netAmountInCents) {
      return result(.manualAllocation);
    }
    PaymentChangeAllocationEntity allocation(
      PaymentChangeReplacementMethodEntity method,
    ) => PaymentChangeAllocationEntity(
      methodId: method.id,
      methodDescription: method.description,
      amountCents: amount,
    );
    final acquirer = receipt.acquirer;
    if (acquirer != null) {
      final matches = candidates
          .where((method) => acquirer.matchesMethod(method.description))
          .toList();
      if (matches.isEmpty) return result(.noMatch);
      if (matches.length > 1 || brand == null || brand.isAcquirer) {
        return result(.selectMethod);
      }
      if (eligible.length > 1) {
        return result(.selectMethod, preselection: allocation(matches.single));
      }
    }
    if (eligible.length > 1) return result(.selectMethod);
    updateAllocations(row, [allocation(candidates.single)]);
    final updated = state;
    if (updated == null || identical(updated, current)) {
      return result(.manualAllocation);
    }
    return result(
      updated.readyForReview(session) ? .readyForPreview : .partial,
      remaining: updated.activeGroup!.portions.single.remainingCents,
    );
  }

  void updateAllocations(
    PaymentChangePortionEntity installment,
    List<PaymentChangeAllocationEntity> lines,
  ) {
    final group = _editable?.activeGroup;
    if (group == null || state?.canAllocate != true) return;
    final position = group.portions.indexWhere(
      (row) => identical(row, installment),
    );
    if (position < 0) return;
    final rows = _explicitAllocations(group);
    final previous = rows[position].allocations.toList();
    final methods = ref
        .read(paymentChangeContextControllerProvider)
        .requireValue
        .eligibleMethodsFor(group);
    for (final line in lines) {
      // A refresh can invalidate an existing line while the operator fixes others.
      if (previous.remove(line)) continue;
      if (line.id != 0 ||
          !methods.any((method) => method.id == line.methodId)) {
        return;
      }
    }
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

  PaymentChangeFailureCode? addInstallment({
    required DateTime dueDate,
    required int amountCents,
  }) {
    final current = _editable;
    final group = current?.activeGroup;
    if (current == null || !current.canAllocate || group == null) {
      return PaymentChangeFailureCode.paymentChangeUnavailable;
    }
    final date = DateTime.utc(dueDate.year, dueDate.month, dueDate.day);
    if (!_validInstallment(group, date, amountCents)) {
      return PaymentChangeFailureCode.invalidInstallment;
    }
    final manualId = _conditionIdFor(atSight: false);
    if (manualId == null) return PaymentChangeFailureCode.invalidCondition;

    final rows = _explicitAllocations(group)
      ..add(
        PaymentChangePortionEntity(
          dueDate: date,
          amountCents: amountCents,
          changeCents: 0,
          financialCreditCents: 0,
          allocations: const [],
        ),
      )
      ..sort((a, b) => a.dueDate.compareTo(b.dueDate));
    _replaceGroup(
      current.activePosition!.code,
      PaymentChangeGroupEntity(
        representation: group.representation,
        baseDate: group.baseDate,
        dueCents: group.dueCents,
        conditionId: manualId,
        composition: null,
        defaultMethodId: null,
        portions: rows,
      ),
    );
    return null;
  }

  PaymentChangeFailureCode? editInstallment(
    PaymentChangePortionEntity installment, {
    required DateTime dueDate,
    required int amountCents,
  }) {
    final current = _editable;
    final group = current?.activeGroup;
    if (current == null || !current.canAllocate || group == null) {
      return PaymentChangeFailureCode.paymentChangeUnavailable;
    }
    final position = group.portions.indexWhere(
      (e) => identical(e, installment),
    );
    if (position < 0 || installment.id != 0) {
      return PaymentChangeFailureCode.invalidInstallment;
    }
    final date = DateTime.utc(dueDate.year, dueDate.month, dueDate.day);
    if (!_validInstallment(group, date, amountCents, except: installment)) {
      return PaymentChangeFailureCode.invalidInstallment;
    }
    if (date == installment.dueDate && amountCents == installment.amountCents) {
      return null;
    }
    if (amountCents < installment.allocatedCents) {
      return PaymentChangeFailureCode.invalidAllocation;
    }
    final conditionId = _conditionIdFor(
      atSight: group.portions.length == 1 && date == group.baseDate,
    );
    if (conditionId == null) return PaymentChangeFailureCode.invalidCondition;

    final rows = group.portions.toList()
      ..[position] = PaymentChangePortionEntity(
        id: installment.id,
        dueDate: date,
        amountCents: amountCents,
        changeCents: installment.changeCents,
        financialCreditCents: installment.financialCreditCents,
        allocations: installment.allocations,
      )
      ..sort((a, b) => a.dueDate.compareTo(b.dueDate));
    _replaceGroup(
      current.activePosition!.code,
      PaymentChangeGroupEntity(
        representation: group.representation,
        baseDate: group.baseDate,
        dueCents: group.dueCents,
        conditionId: conditionId,
        composition: null,
        defaultMethodId: group.defaultMethodId,
        portions: rows,
      ),
    );
    return null;
  }

  bool _validInstallment(
    PaymentChangeGroupEntity group,
    DateTime date,
    int amountCents, {
    PaymentChangePortionEntity? except,
  }) =>
      amountCents > 0 &&
      !date.isBefore(group.baseDate) &&
      !group.portions.any(
        (row) => !identical(row, except) && row.dueDate == date,
      );

  int? _conditionIdFor({required bool atSight}) {
    final options = ref
        .read(paymentChangeContextControllerProvider)
        .requireValue
        .context
        .replacementOptions;
    return atSight ? options?.atSightConditionId : options?.manualConditionId;
  }

  void removeInstallment(int position) {
    final current = _editable;
    final group = current?.activeGroup;
    if (current == null || group == null || group.portions.length <= 1) return;
    if (position < 0 || position >= group.portions.length) return;
    if (!group.canRemoveInstallment(group.portions[position])) return;
    final row = group.portions[position];
    final rows = _explicitAllocations(group)..removeAt(position);
    final first = rows.first;
    final conditionId = _conditionIdFor(
      atSight: rows.length == 1 && first.dueDate == group.baseDate,
    );
    if (conditionId == null) return;

    // Reopen the shortfall without carrying any excess into the surviving rows.
    final shortfall = group.dueCents - (group.enteredCents - row.amountCents);
    final openCents = shortfall.clamp(0, row.amountCents).toInt();
    if (openCents > 0) {
      rows[0] = first.withAllocations(
        first.allocations,
        amount: first.amountCents + openCents,
      );
    }
    _replaceGroup(
      current.activePosition!.code,
      PaymentChangeGroupEntity(
        representation: group.representation,
        baseDate: group.baseDate,
        dueCents: group.dueCents,
        conditionId: conditionId,
        composition: null,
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
      state!.activePosition!.code,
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
        !current.canAllocate ||
        current.activePosition?.code != index ||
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
      current.activePosition!.code,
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

  bool applyGeneratedSchedule(PaymentChangeGroupEntity group) {
    final current = _editable;
    final index = current?.activePosition?.code;
    if (current == null ||
        index == null ||
        current.activeGroup?.representation != group.representation ||
        group.portions.isEmpty ||
        group.baseDate != current.activeGroup!.baseDate ||
        group.dueCents != current.activeDueCents ||
        !group.amountMatches) {
      return false;
    }
    final draft = current.draft;
    final groups = draft.groups.toList()..[index] = group;
    state = current
        .withDraft(
          _withGroups(draft, groups),
          generatedGroups: {...current.generatedGroups, group.representation},
          groupsNeedingRecalculation: {...current.groupsNeedingRecalculation}
            ..remove(group.representation),
        )
        .withGroup(current.activePosition, step: .payments);
    return true;
  }

  PaymentChangeDraftEntity _withGroups(
    PaymentChangeDraftEntity draft,
    List<PaymentChangeGroupEntity> groups,
  ) => PaymentChangeDraftEntity(
    discount: draft.discount,
    surcharge: draft.surcharge,
    groups: groups,
  );

  void _replaceGroup(int index, PaymentChangeGroupEntity group) {
    final current = state!;
    if (!current.canAllocate) return;
    final draft = current.draft;
    final groups = draft.groups.toList()..[index] = group;
    state = current.withDraft(_withGroups(draft, groups));
  }

  void applyDueAmounts(Map<PaymentChangeRepresentation, int> amounts) {
    final current = _editable;
    if (current == null ||
        !current.groupsNeedingRecalculation.every(amounts.containsKey)) {
      return;
    }
    final draft = current.draft;
    state = current.withDraft(
      _withGroups(draft, [
        for (final group in draft.groups)
          if (current.groupsNeedingRecalculation.contains(group.representation))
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
      ]),
      groupsNeedingRecalculation: const {},
    );
  }
}
