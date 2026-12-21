part of '../payment_financial_page.dart';

class _PaymentAllocationEditor extends HookWidget {
  final Map<int, String> choices;
  final PaymentChangeAllocationEntity? initial;
  final int remaining;
  final ValueChanged<PaymentChangeAllocationEntity> onSubmit;
  final VoidCallback onCancel;
  const _PaymentAllocationEditor({
    super.key,
    required this.onSubmit,
    required this.onCancel,
    required this.choices,
    required this.initial,
    required this.remaining,
  });

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final form = useMemoized(GlobalKey<FormState>.new);
    final method = useState<int?>(
      choices.containsKey(initial?.methodId) ? initial?.methodId : null,
    );
    final start = initial?.amountCents ?? (remaining > 0 ? remaining : 0);
    final amount = useState<int?>(start);
    final excess =
        (amount.value ?? 0) - (remaining + (initial?.amountCents ?? 0));
    return Form(
      key: form,
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(Sizes.p16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              BaseText.titleMedium(
                initial == null ? l.newPaymentMethod : l.paymentMethod,
              ),
              if (initial == null) PaymentMoney(l.missing, remaining),
              gapH8,
              PaymentSelector(
                label: l.paymentMethod,
                selected: method.value,
                choices: choices,
                onChanged: (id) => method.value = id,
              ),
              Row(
                children: [
                  Expanded(
                    child: PaymentAmountField(
                      initial: start,
                      onChanged: (v) => amount.value = v,
                    ),
                  ),
                  gapW8,
                  PrimaryButton(
                    text: l.confirm,
                    onPressed: method.value == null || excess > 0
                        ? null
                        : () {
                            if (!form.currentState!.validate()) return;
                            primaryFocus?.unfocus();
                            onSubmit(
                              PaymentChangeAllocationEntity(
                                id: initial?.id ?? 0,
                                methodId: method.value!,
                                amountCents: amount.value!,
                              ),
                            );
                          },
                  ),
                ],
              ),
              if (excess > 0) PaymentErrorText(l.paymentExcess, cents: excess),
              if (initial != null)
                PrimaryTextButton(text: l.cancel, onPressed: onCancel),
            ],
          ),
        ),
      ),
    );
  }
}
