part of '../payment_financial_page.dart';

class _PaymentScheduleFields extends ConsumerWidget {
  const _PaymentScheduleFields();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final session = ref
        .watch(paymentChangeContextControllerProvider)
        .requireValue
        .context;
    final state = ref.watch(paymentChangeDraftControllerProvider)!;
    final group = state.activeGroup!;
    final controller = ref.read(paymentChangeDraftControllerProvider.notifier);
    final conditions = {for (final c in session.conditions) c.id: c};

    final credit = group.portions.fold<int>(
      0,
      (sum, p) => sum + p.financialCreditCents,
    );
    final change = group.portions.fold<int>(0, (sum, p) => sum + p.changeCents);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        PaymentDateButton(
          label: l.paymentBaseDate,
          date: group.baseDate,
          onChanged: (date) => controller.editSchedule(baseDate: date),
        ),
        PaymentSelector(
          label: l.paymentTerms,
          selected: group.conditionId,
          selectedLabel: paymentConditionLabel(
            group,
            conditions[group.conditionId],
          ),
          choices: {
            for (final c in conditions.values)
              if (!c.internalReadSale) c.id: c.description,
          },
          onChanged: (id) => controller.editSchedule(condition: conditions[id]),
        ),
        PaymentSelector(
          label: l.paymentDefaultMethod,
          selected: group.defaultMethodId,
          choices: {
            for (final method in session.defaultPaymentMethods)
              method.id: method.description,
          },
          onChanged: (id) => controller.editSchedule(defaultMethodId: id),
        ),
        if (group.defaultMethodId != null)
          PrimaryTextButton(
            text: l.paymentClearDefault,
            onPressed: () =>
                controller.editSchedule(annulDefaultMethodId: true),
          ),
        PaymentDue(state),
        PaymentMoney(l.paymentEntered, group.enteredCents),
        if (state.activeDueCents != null &&
            group.enteredCents != group.dueCents)
          PaymentErrorText(
            group.enteredCents < group.dueCents
                ? l.paymentRemaining
                : l.paymentExcess,
            cents: (group.dueCents - group.enteredCents).abs(),
          ),
        Wrap(
          alignment: WrapAlignment.spaceEvenly,
          children: [
            _AdjustmentButton(
              label: l.discount,
              entry: state.draft.discount,
              discount: true,
            ),
            _AdjustmentButton(label: l.surcharge, entry: state.draft.surcharge),
          ],
        ),

        if (credit != 0) PaymentMoney(l.paymentCredit, credit),
        if (change != 0) PaymentMoney(l.paymentCashChange, change),
        if (conditions[group.conditionId]?.internalReadSale == false)
          PrimaryTextButton(
            text: l.paymentGenerate,
            onPressed: () async {
              if (group.portions.isNotEmpty) {
                final confirmed = await showAlertDialog(
                  context: context,
                  title: l.paymentGenerate,
                  content: l.paymentReplace,
                  cancelActionText: l.cancel,
                  defaultActionText: l.confirm,
                );
                if (!context.mounted ||
                    confirmed != true ||
                    !identical(
                      ref.read(paymentChangeDraftControllerProvider),
                      state,
                    )) {
                  return;
                }
              }
              await ref
                  .read(paymentChangeEditorControllerProvider.notifier)
                  .generateInstallments(confirmReplacement: true);
            },
          ),
      ],
    );
  }
}

class _AdjustmentButton extends ConsumerWidget {
  const _AdjustmentButton({
    required this.label,
    required this.entry,
    this.discount = false,
  });
  final String label;
  final PaymentChangeAdjustmentEntity? entry;
  final bool discount;
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final percent = entry?.type == PaymentChangeAdjustmentType.percentage;
    final amount = (entry?.value ?? 0).formatHundredths();
    return PrimaryTextButton(
      text: (entry?.value ?? 0) == 0
          ? '+ $label'
          : '$label  $amount${percent ? '%' : ''}',
      onPressed: ref.watch(paymentChangeEditorControllerProvider).isLoading
          ? null
          : () async {
              final result = await showModalPage<PaymentChangeAdjustmentEntity>(
                _PaymentAdjustmentEditor(title: label, initial: entry),
                context,
              );
              if (!context.mounted || result == null) return;
              ref
                  .read(paymentChangeEditorControllerProvider.notifier)
                  .updateDiscountOrSurcharge(result, discount: discount);
            },
    );
  }
}
