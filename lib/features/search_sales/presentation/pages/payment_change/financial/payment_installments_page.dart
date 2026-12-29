part of 'payment_financial_page.dart';

typedef PaymentScheduleAction = ({bool unchanged, VoidCallback submit});

class PaymentInstallmentsPage extends ConsumerWidget {
  const PaymentInstallmentsPage({super.key, required this.action});
  final ValueNotifier<PaymentScheduleAction?> action;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(paymentChangeDraftControllerProvider);
    if (state?.activeGroup == null) return const SizedBox.shrink();
    final l = context.l10n;
    final generation = ref.watch(paymentChangeEditorControllerProvider);
    return _PaymentGroupView(
      slivers: [
        const SliverToBoxAdapter(child: _PaymentCurrentSummary()),
        gapSliverH8,
        SliverToBoxAdapter(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              BaseText.titleMedium(l.paymentNewPayments),
              _PaymentScheduleFields(action: action),
              if (generation.hasError)
                PaymentErrorText(l.paymentFeedback(generation.error)),
            ],
          ),
        ),
      ],
    );
  }
}
