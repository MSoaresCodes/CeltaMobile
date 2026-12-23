part of '../payment_financial_page.dart';

class _PaymentCurrentSummary extends ConsumerWidget {
  const _PaymentCurrentSummary();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final original = ref.watch(
      paymentChangeContextControllerProvider.select((s) => s.value?.original),
    );
    final representation = ref.watch(
      paymentChangeDraftControllerProvider.select(
        (s) => s?.activeGroup?.representation,
      ),
    );
    final group = original?.groups
        .where((group) => group.representation == representation)
        .firstOrNull;
    if (original == null || group == null) return const SizedBox.shrink();

    final l = context.l10n;
    final condition = original.conditions
        .where((condition) => condition.id == group.conditionId)
        .firstOrNull;
    final methodNames = {
      for (final method in original.defaultPaymentMethods)
        method.id: method.description,
      for (final method in original.installmentPaymentMethods)
        method.id: method.description,
    };
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(Sizes.p12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            BaseText.titleMedium(l.paymentCurrentPayments),
            TitleAndSubTitle(
              title: l.paymentTerms,
              subTitle: condition?.description ?? group.conditionId.toString(),
            ),
            if (group.portions.length > 1)
              PaymentMoney(l.paymentNetDue, group.dueCents),
            for (final row in group.portions) ...[
              const Divider(),
              PaymentMoney(row.dueDate.formatDate(), row.amountCents),
              for (final allocation in row.effectiveAllocations(
                group.defaultMethodId,
              ))
                PaymentMoney(
                  allocation.methodDescription ??
                      methodNames[allocation.methodId] ??
                      allocation.methodId.toString(),
                  allocation.amountCents,
                ),
              if (row.financialCreditCents > 0)
                PaymentMoney(l.paymentCredit, row.financialCreditCents),
              if (row.changeCents > 0)
                PaymentMoney(l.paymentCashChange, row.changeCents),
            ],
          ],
        ),
      ),
    );
  }
}
