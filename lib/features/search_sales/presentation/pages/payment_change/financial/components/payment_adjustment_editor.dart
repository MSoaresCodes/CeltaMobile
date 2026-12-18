part of '../payment_financial_page.dart';

class _PaymentAdjustmentEditor extends HookWidget {
  final String title;
  final PaymentChangeAdjustmentEntity? initial;
  const _PaymentAdjustmentEditor({required this.title, required this.initial});

  @override
  Widget build(BuildContext context) {
    final form = useMemoized(GlobalKey<FormState>.new);
    final hasAdjustment = (initial?.value ?? 0) != 0;
    final value = useRef<int?>(initial?.value);
    final percent = useState(
      initial?.type == PaymentChangeAdjustmentType.percentage,
    );
    final l10n = context.l10n;
    return Form(
      key: form,
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(Sizes.p16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            BaseText.titleMedium(title),
            BaseSwitch(
              title: l10n.paymentPercent,
              value: percent.value,
              onChanged: (v) => percent.value = v,
            ),
            PaymentAmountField(
              initial: hasAdjustment ? initial?.value : null,
              allowZero: hasAdjustment,
              onChanged: (v) => value.value = v,
            ),
            gapH16,
            PrimaryButton(
              text: l10n.paymentApply,
              onPressed: () {
                if (!form.currentState!.validate()) return;
                context.pop(
                  PaymentChangeAdjustmentEntity(
                    type: percent.value
                        ? PaymentChangeAdjustmentType.percentage
                        : PaymentChangeAdjustmentType.cents,
                    value: value.value!,
                  ),
                );
              },
            ),
            PrimaryTextButton(
              text: l10n.cancel,
              onPressed: () => context.pop(),
            ),
          ],
        ),
      ),
    );
  }
}
