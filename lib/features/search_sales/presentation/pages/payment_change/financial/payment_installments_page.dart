part of 'payment_financial_page.dart';

class PaymentInstallmentsPage extends ConsumerWidget {
  const PaymentInstallmentsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(paymentChangeDraftControllerProvider);
    if (state?.activeGroup == null) return const SizedBox.shrink();
    // final draft = state!.draft;
    final l = context.l10n;
    final generation = ref.watch(paymentChangeEditorControllerProvider);
    // final canAdjust = draft.groups.every((g) => g.portions.length == 1);
    return _PaymentGroupView(
      slivers: [
        const SliverToBoxAdapter(child: _PaymentCurrentSummary()),
        gapSliverH8,
        SliverToBoxAdapter(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              BaseText.titleMedium(l.paymentNewPayments),
              // Wrap(
              //   children: [
              //     if (canAdjust || (draft.discount?.value ?? 0) != 0)
              //       _AdjustmentButton(
              //         label: l.discount,
              //         entry: draft.discount,
              //         discount: true,
              //         enabled: canAdjust && !generation.isLoading,
              //       ),
              //     if (canAdjust || (draft.surcharge?.value ?? 0) != 0)
              //       _AdjustmentButton(
              //         label: l.surcharge,
              //         entry: draft.surcharge,
              //         enabled: canAdjust && !generation.isLoading,
              //       ),
              //   ],
              // ),
              const _PaymentScheduleFields(),
              if (generation.hasError)
                PaymentErrorText(l.paymentFeedback(generation.error)),
            ],
          ),
        ),
      ],
    );
  }
}
