part of '../payment_financial_page.dart';

class _PaymentPortionEditor extends HookWidget {
  final PaymentChangePortionEntity? initial;
  final PaymentChangeDraftState draft;
  final DateTime baseDate;
  final String? defaultMethod;
  final List<PaymentChangeMethodEntity> methods;
  const _PaymentPortionEditor({
    this.initial,
    required this.draft,
    required this.baseDate,
    required this.methods,
    required this.defaultMethod,
  });

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final form = useMemoized(GlobalKey<FormState>.new);
    final date = useState(initial?.dueDate ?? baseDate);
    final available = draft.availableForPortion(initial);
    final initialAmount =
        initial?.amountCents ??
        (available != null && available > 0 ? available : null);
    final amount = useState<int?>(initialAmount);
    final splits = useState<List<PaymentChangeAllocationEntity>>(
      initial?.allocations ?? const [],
    );
    final allocated = splits.value.fold<int>(
      0,
      (sum, row) => sum + row.amountCents,
    );
    final remainder = (amount.value ?? 0) - allocated;
    final excess =
        (initial?.changeCents ?? 0) + (initial?.financialCreditCents ?? 0);
    final balanced = excess > 0 ? remainder == -excess : remainder >= 0;

    Future<void> edit([int? index]) async {
      final row = await showModalPage<PaymentChangeAllocationEntity>(
        _PaymentAllocationEditor(
          methods: methods,
          initial: index == null ? null : splits.value[index],
          remaining: (amount.value ?? 0) - allocated,
        ),
        context,
      );
      if (!context.mounted || row == null) return;
      final rows = splits.value.toList();
      if (index == null) {
        rows.add(row);
      } else {
        rows[index] = row;
      }
      splits.value = rows;
    }

    return Form(
      key: form,
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(Sizes.p16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            BaseText.titleMedium(l.paymentPortion),
            PaymentDue(draft),
            if (available != null)
              PaymentMoney(
                available < 0 ? l.paymentExcess : l.paymentRemaining,
                available.abs(),
              ),
            PaymentDateButton(
              label: l.salePaymentDueDate,
              date: date.value,
              onChanged: (v) => date.value = v,
            ),
            PaymentAmountField(
              initial: initialAmount,
              onChanged: (v) => amount.value = v,
            ),
            gapH12,
            if (remainder > 0 && defaultMethod != null)
              PaymentMoney(
                '${l.paymentUnallocated} ($defaultMethod)',
                remainder,
              ),
            if ((initial?.financialCreditCents ?? 0) != 0)
              PaymentMoney(l.paymentCredit, initial!.financialCreditCents),
            if ((initial?.changeCents ?? 0) != 0)
              PaymentMoney(l.paymentCashChange, initial!.changeCents),
            for (final (index, row) in splits.value.indexed)
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(Sizes.p8),
                  child: Column(
                    children: [
                      PaymentMoney(
                        methods
                                .where((m) => m.id == row.methodId)
                                .firstOrNull
                                ?.description ??
                            row.methodId.toString(),
                        row.amountCents,
                      ),
                      Wrap(
                        children: [
                          PrimaryTextButton(
                            text: l.edit,
                            onPressed: () => edit(index),
                          ),
                          PrimaryTextButton(
                            text: l.remove,
                            onPressed: () =>
                                splits.value = (splits.value.toList()
                                  ..removeAt(index)),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            if (methods.isNotEmpty)
              PrimaryTextButton(
                text: splits.value.isEmpty && defaultMethod != null
                    ? l.paymentSplit
                    : l.paymentAddMethod,
                onPressed: () => edit(),
              ),
            if (!balanced)
              PaymentErrorText(
                excess > 0 ? l.paymentCheckTotals : l.paymentSplitTotal,
              ),
            gapH16,
            PrimaryButton(
              text: l.paymentApply,
              onPressed: () {
                if (!form.currentState!.validate() || !balanced) return;
                context.pop(
                  PaymentChangePortionEntity(
                    id: initial?.id ?? 0,
                    dueDate: date.value,
                    amountCents: amount.value!,
                    changeCents: initial?.changeCents ?? 0,
                    financialCreditCents: initial?.financialCreditCents ?? 0,
                    allocations: splits.value,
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
