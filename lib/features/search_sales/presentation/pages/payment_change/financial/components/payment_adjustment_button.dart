part of '../payment_financial_page.dart';

// ignore: unused_element
class _AdjustmentButton extends ConsumerWidget {
  const _AdjustmentButton({
    required this.label,
    required this.entry,
    required this.enabled,
    // ignore: unused_element_parameter
    this.discount = false,
  });
  final String label;
  final PaymentChangeAdjustmentEntity? entry;
  final bool discount;
  final bool enabled;
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final percent = entry?.type == PaymentChangeAdjustmentType.percentage;
    final amount = (entry?.value ?? 0).formatHundredths();
    return PrimaryTextButton(
      text: (entry?.value ?? 0) == 0
          ? '+ $label'
          : '$label  $amount${percent ? '%' : ''}',
      onPressed: !enabled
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
    void onSubmit() {
      if (!form.currentState!.validate()) return;
      context.pop(
        PaymentChangeAdjustmentEntity(
          type: percent.value
              ? PaymentChangeAdjustmentType.percentage
              : PaymentChangeAdjustmentType.cents,
          value: value.value!,
        ),
      );
    }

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
              onSubmit: onSubmit,
            ),
            gapH16,
            PrimaryButton(text: l10n.paymentApply, onPressed: onSubmit),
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
