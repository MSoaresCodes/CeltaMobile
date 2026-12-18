part of '../payment_financial_page.dart';

class _PaymentInstallments extends ConsumerWidget {
  const _PaymentInstallments();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final draft = ref.watch(paymentChangeDraftControllerProvider)!;
    final group = draft.activeGroup!;
    final session = ref
        .watch(paymentChangeContextControllerProvider)
        .requireValue
        .context;
    final methods = {
      for (final m in [
        ...session.defaultPaymentMethods,
        ...session.installmentPaymentMethods,
      ])
        m.id: m.description,
    };

    final defaultMethod = methods[group.defaultMethodId];
    void apply(List<PaymentChangePortionEntity> rows) {
      if (!context.mounted ||
          !identical(ref.read(paymentChangeDraftControllerProvider), draft)) {
        return;
      }
      ref
          .read(paymentChangeDraftControllerProvider.notifier)
          .editSchedule(portions: rows);
    }

    Future<void> edit([int? index]) async {
      final result = await showModalPage<PaymentChangePortionEntity>(
        _PaymentPortionEditor(
          draft: draft,
          initial: index == null ? null : group.portions[index],
          baseDate: group.baseDate,
          methods: session.installmentPaymentMethods,
          defaultMethod: defaultMethod,
        ),
        context,
      );
      if (result == null) return;
      final rows = group.portions.toList();
      if (index == null) {
        rows.add(result);
      } else {
        rows[index] = result;
      }
      apply(rows);
    }

    return SliverList.builder(
      itemCount: group.portions.length + 1,
      itemBuilder: (context, index) {
        if (index == group.portions.length) {
          return PrimaryTextButton(
            text: l.paymentAddPortion,
            onPressed: () => edit(),
          );
        }
        final row = group.portions[index];
        return Card(
          child: Padding(
            padding: const EdgeInsets.all(Sizes.p12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                PaymentMoney(
                  '${l.paymentPortion} ${index + 1}',
                  row.amountCents,
                ),
                TitleAndSubTitle(
                  title: l.salePaymentDueDate,
                  subTitle: MaterialLocalizations.of(
                    context,
                  ).formatShortDate(row.dueDate),
                ),
                if (row.remainingCents > 0 && defaultMethod != null)
                  PaymentMoney(defaultMethod, row.remainingCents),
                for (final split in row.allocations)
                  PaymentMoney(
                    methods[split.methodId] ?? split.methodId.toString(),
                    split.amountCents,
                  ),
                if (row.financialCreditCents != 0)
                  PaymentMoney(l.paymentCredit, row.financialCreditCents),
                if (row.changeCents != 0)
                  PaymentMoney(l.paymentCashChange, row.changeCents),
                Wrap(
                  alignment: WrapAlignment.end,
                  children: [
                    PrimaryTextButton(
                      text: l.edit,
                      onPressed: () => edit(index),
                    ),
                    PrimaryTextButton(
                      text: l.remove,
                      onPressed: () async {
                        final remove = await showAlertDialog(
                          context: context,
                          title: l.removeItem,
                          cancelActionText: l.cancel,
                          defaultActionText: l.remove,
                          isDestructiveAction: true,
                        );
                        if (remove == true) {
                          apply(group.portions.toList()..removeAt(index));
                        }
                      },
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
