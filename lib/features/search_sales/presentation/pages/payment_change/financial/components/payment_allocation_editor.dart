part of '../payment_financial_page.dart';

class _PaymentAllocationEditor extends HookWidget {
  final List<PaymentChangeMethodEntity> methods;
  final PaymentChangeAllocationEntity? initial;
  final int remaining;
  final PaymentChangeAllocationEntity? source;
  final ValueChanged<PaymentChangeAllocationEntity> onSubmit;
  final VoidCallback onCancel;
  const _PaymentAllocationEditor({
    super.key,
    required this.onSubmit,
    required this.onCancel,
    required this.methods,
    required this.initial,
    required this.remaining,
    this.source,
  });

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final form = useMemoized(GlobalKey<FormState>.new);
    final choices = {
      for (final method in methods)
        if (method.id != source?.methodId) method.id: method.description,
    };
    final method = useState<int?>(
      choices.containsKey(initial?.methodId) ? initial?.methodId : null,
    );
    final start = source != null
        ? null
        : initial?.amountCents ?? (remaining > 0 ? remaining : 0);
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
              if (initial == null && source == null)
                PaymentMoney(l.missing, remaining),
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
                    onPressed:
                        method.value == null ||
                            excess > 0 ||
                            (source != null && excess == 0)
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
              if (source case final line? when excess < 0)
                PaymentMoney(
                  methods
                          .where((m) => m.id == line.methodId)
                          .firstOrNull
                          ?.description ??
                      line.methodId.toString(),
                  -excess,
                ),
              if (excess > 0) PaymentErrorText(l.paymentExcess, cents: excess),
              if (source != null && excess == 0)
                PaymentErrorText(l.paymentInvalidAmount),
              if (initial != null || source != null)
                PrimaryTextButton(text: l.cancel, onPressed: onCancel),
            ],
          ),
        ),
      ),
    );
  }
}
