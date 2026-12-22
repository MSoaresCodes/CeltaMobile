part of '../payment_financial_page.dart';

class _PaymentScheduleFields extends ConsumerWidget {
  const _PaymentScheduleFields();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final state = ref.watch(paymentChangeDraftControllerProvider)!;
    final group = state.activeGroup!;
    final immediate = ref.watch(
      paymentChangeContextControllerProvider.select(
        (s) => s.value?.immediateCondition,
      ),
    );
    final paid = group.paidCents;
    final balance = group.paymentBalanceCents;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        PaymentMoney(
          state.activeDueCents == null
              ? l.paymentLastConfirmedDue
              : l.paymentNetDue,
          group.dueCents,
        ),
        PaymentMoney(l.paymentEntered, paid),
        if (immediate != null &&
            (group.portions.length > 1 ||
                group.portions.singleOrNull?.dueDate != group.baseDate))
          PrimaryTextButton(
            text: l.paymentConvertAtSight,
            onPressed: () async {
              if (group.portions.any((row) => row.allocations.isNotEmpty) ||
                  group.defaultMethodId != null) {
                final confirmed = await showAlertDialog(
                  context: context,
                  title: l.paymentConvertAtSight,
                  content: l.paymentReplaceAtSight,
                  cancelActionText: l.cancel,
                  defaultActionText: l.confirm,
                );
                if (!context.mounted || confirmed != true) {
                  return;
                }
              }
              ref
                  .read(paymentChangeDraftControllerProvider.notifier)
                  .applyImmediatePayment();
            },
          ),
        if (group.portions.length == 1 && immediate?.id == group.conditionId)
          TitleAndSubTitle(title: l.paymentTerms, subTitle: l.immediatePayment),
        if (state.activeDueCents != null && balance != 0)
          PaymentErrorText(
            balance > 0 ? l.paymentRemaining : l.paymentExcess,
            cents: balance.abs(),
          ),
        //! removing discount and increment options
        // if (state.draft.groups.every((g) => g.portions.length == 1))
        //   Wrap(
        //     alignment: WrapAlignment.spaceEvenly,
        //     children: [
        //       _AdjustmentButton(
        //         label: l.discount,
        //         entry: state.draft.discount,
        //         discount: true,
        //       ),
        //       _AdjustmentButton(
        //         label: l.surcharge,
        //         entry: state.draft.surcharge,
        //       ),
        //     ],
        //   ),
      ],
    );
  }
}

// ignore: unused_element
class _AdjustmentButton extends ConsumerWidget {
  const _AdjustmentButton({
    required this.label,
    required this.entry,
    // ignore: unused_element_parameter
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
              final editor = ref.read(
                paymentChangeEditorControllerProvider.notifier,
              );
              editor.updateDiscountOrSurcharge(result, discount: discount);
              await editor.recalculate();
            },
    );
  }
}
