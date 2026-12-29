part of '../payment_financial_page.dart';

class _PaymentAllocationEditor extends HookWidget {
  final List<PaymentChangeReplacementMethodEntity> methods;
  final PaymentChangeAllocationEntity? initial;
  final PaymentChangeAllocationEntity? preselection;
  final int remaining;
  final ValueChanged<PaymentChangeAllocationEntity> onSubmit;
  final VoidCallback onCancel;
  const _PaymentAllocationEditor({
    super.key,
    required this.onSubmit,
    required this.onCancel,
    required this.methods,
    required this.initial,
    required this.preselection,
    required this.remaining,
  });

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final form = useMemoized(GlobalKey<FormState>.new);
    final suggested = methods.any((m) => m.id == preselection?.methodId)
        ? preselection
        : null;
    final methodId = useState<int?>(initial?.methodId ?? suggested?.methodId);
    final method = methods
        .where((item) => item.id == methodId.value)
        .firstOrNull;
    final start =
        initial?.amountCents ??
        suggested?.amountCents ??
        (remaining > 0 ? remaining : 0);
    final amount = useState<int?>(start);
    final excess =
        (amount.value ?? 0) - (remaining + (initial?.amountCents ?? 0));

    void submit(PaymentChangeReplacementMethodEntity method) {
      if (!form.currentState!.validate()) return;
      primaryFocus?.unfocus();
      onSubmit(
        PaymentChangeAllocationEntity(
          id: initial?.id ?? 0,
          methodId: method.id,
          methodDescription: method.description,
          amountCents: amount.value!,
        ),
      );
    }

    return Form(
      key: form,
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(Sizes.p8),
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
                selected: method?.id,
                methods: methods,
                onChanged: (id) => methodId.value = id,
              ),
              Row(
                children: [
                  Expanded(
                    child: PaymentAmountField(
                      initial: start,
                      onChanged: (v) => amount.value = v,
                      onSubmit: method == null || excess > 0
                          ? null
                          : () => submit(method),
                    ),
                  ),
                  gapW8,
                  PrimaryButton(
                    text: l.confirm,
                    onPressed: method == null || excess > 0
                        ? null
                        : () => submit(method),
                  ),
                ],
              ),
              if (excess > 0) PaymentErrorText(l.paymentExcess, cents: excess),
              if (initial != null)
                PrimaryTextButton(
                  text: l.cancel,
                  onPressed: onCancel,
                  color: Colors.red,
                ),
            ],
          ),
        ),
      ),
    );
  }
}
