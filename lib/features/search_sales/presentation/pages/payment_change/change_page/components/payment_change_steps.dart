part of '../payment_change_page.dart';

enum _PaymentStep { customer, payments, review }

class _PaymentChangeSteps extends StatelessWidget {
  final _PaymentStep current;
  final ValueChanged<_PaymentStep>? onPrevious;
  const _PaymentChangeSteps({required this.current, required this.onPrevious});

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final colors = context.theme.colorScheme;
    final labels = [l.customer, l.paymentMethods, l.paymentReview];
    VoidCallback? action(_PaymentStep step) =>
        step.index < current.index && onPrevious != null
        ? () => onPrevious!(step)
        : null;

    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: Sizes.p12,
        vertical: Sizes.p8,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (final step in _PaymentStep.values)
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: Sizes.p4),
                child: Semantics(
                  selected: step == current,
                  button: action(step) != null,
                  onTap: action(step),
                  label:
                      '${l.step} ${step.index + 1} / ${labels.length}, ${labels[step.index]}',
                  excludeSemantics: true,
                  child: Material(
                    color: Colors.transparent,
                    child: InkWell(
                      onTap: action(step),
                      borderRadius: BorderRadius.circular(Sizes.p8),
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(minHeight: Sizes.p48),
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
                            gapH8,
                            BaseText.bodySmall(
                              '${step.index < current.index ? '✓' : step.index + 1} ${labels[step.index]}',
                              textAlign: TextAlign.center,
                              fontWeight: step == current
                                  ? FontWeight.bold
                                  : FontWeight.normal,
                              color: step == current
                                  ? colors.primary
                                  : colors.onSurfaceVariant,
                            ),
                          ],
                        ),
                      ),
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
