part of '../payment_change_page.dart';

class _PaymentChangeSteps extends StatelessWidget {
  final PaymentDraftStep current;
  final VoidCallback? Function(PaymentDraftStep) action;
  const _PaymentChangeSteps({required this.current, required this.action});

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final colors = context.theme.colorScheme;
    final labels = <PaymentDraftStep, String>{
      .customer: l.customer,
      .installments: l.installments,
      .payments: l.paymentsStep,
      .review: l.reviewStep,
    };

    final actions = {for (final step in labels.keys) step: action(step)};
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (final (index, step) in labels.keys.indexed)
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: Sizes.p4),
                child: Material(
                  color: Colors.transparent,
                  child: InkWell(
                    onTap: actions[step],
                    borderRadius: BorderRadius.circular(Sizes.p8),
                    child: Column(
                      children: [
                        AnimatedContainer(
                          duration: const Duration(milliseconds: 180),
                          height: Sizes.p4,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(Sizes.p4),
                            color: step.index <= current.index
                                ? colors.primary
                                : colors.surfaceContainerHighest,
                          ),
                        ),
                        const Spacer(),
                        gapH12,
                        BaseText.bodySmall(
                          '${step.index < current.index ? '✓' : index + 1} ${labels[step]}',
                          textAlign: TextAlign.center,
                          fontWeight: step == current
                              ? FontWeight.bold
                              : FontWeight.normal,
                          color: step == current
                              ? colors.primary
                              : actions[step] == null
                              ? context.theme.disabledColor
                              : colors.onSurfaceVariant,
                        ),
                        const Spacer(),
                        gapH12,
                      ],
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
