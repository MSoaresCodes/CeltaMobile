part of '../payment_financial_page.dart';

class _PaymentAllocationEditor extends HookWidget {
  final List<PaymentChangeMethodEntity> methods;
  final PaymentChangeAllocationEntity? initial;
  final int remaining;
  const _PaymentAllocationEditor({
    required this.methods,
    required this.initial,
    required this.remaining,
  });

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final form = useMemoized(GlobalKey<FormState>.new);
    final choices = {
      for (final method in methods) method.id: method.description,
    };
    final method = useState<int?>(
      choices.containsKey(initial?.methodId) ? initial?.methodId : null,
    );
    final start = initial?.amountCents ?? (remaining > 0 ? remaining : 0);
    final amount = useRef<int?>(start);
    return Form(
      key: form,
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(Sizes.p16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            BaseText.titleMedium(l.paymentSplit),
            gapH16,
            PaymentSelector(
              label: l.paymentMethod,
              selected: method.value,
              choices: choices,
              onChanged: (id) => method.value = id,
            ),
            PaymentAmountField(
              initial: start,
              onChanged: (v) => amount.value = v,
            ),
            gapH16,
            PrimaryButton(
              text: l.paymentApply,
              onPressed: method.value == null
                  ? null
                  : () {
                      if (!form.currentState!.validate()) return;
                      context.pop(
                        PaymentChangeAllocationEntity(
                          id: initial?.id ?? 0,
                          methodId: method.value!,
                          amountCents: amount.value!,
                        ),
                      );
                    },
            ),
            PrimaryTextButton(text: l.cancel, onPressed: () => context.pop()),
          ],
        ),
      ),
    );
  }
}
