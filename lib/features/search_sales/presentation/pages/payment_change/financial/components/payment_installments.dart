part of '../payment_financial_page.dart';

class _PaymentInstallments extends ConsumerWidget {
  const _PaymentInstallments();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final state = ref.watch(paymentChangeDraftControllerProvider)!;
    final group = state.activeGroup!;

    final methods = ref.watch(
      paymentChangeContextControllerProvider.select(
        (s) => s.requireValue.context.installmentPaymentMethods,
      ),
    );
    final names = {for (final m in methods) m.id: m.description};
    return SliverList.builder(
      itemCount: group.portions.length,
      itemBuilder: (context, position) {
        final row = group.portions[position];
        final lines = row.effectiveAllocations(group.defaultMethodId);
        final remaining =
            row.paymentTotalCents -
            lines.fold<int>(0, (sum, line) => sum + line.amountCents);

        void apply(List<PaymentChangeAllocationEntity> allocations) {
          if (!context.mounted ||
              !identical(
                ref.read(paymentChangeDraftControllerProvider),
                state,
              )) {
            return;
          }
          ref
              .read(paymentChangeDraftControllerProvider.notifier)
              .updateAllocations(position, allocations);
        }

        return HookBuilder(
          key: ObjectKey(row),
          builder: (context) {
            final editing = useState<int?>(null);
            final splitting = useState<int?>(null);
            final index = editing.value;
            final splitIndex = splitting.value;
            final source = splitIndex == null ? null : lines[splitIndex];
            void reset() {
              editing.value = null;
              splitting.value = null;
            }

            void submit(PaymentChangeAllocationEntity result) {
              final next = lines.toList();
              if (splitIndex != null && source != null) {
                next[splitIndex] = PaymentChangeAllocationEntity(
                  id: source.id,
                  methodId: source.methodId,
                  amountCents: source.amountCents - result.amountCents,
                );
                next.insert(splitIndex + 1, result);
              } else if (index == null) {
                next.add(result);
              } else {
                next[index] = result;
              }
              reset();
              apply(next);
            }

            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (group.portions.length > 1)
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Flexible(
                        child: PaymentMoney(
                          '${l.paymentPortion} ${position + 1}',
                          row.amountCents,
                        ),
                      ),
                      if (row.changeCents == 0 && row.financialCreditCents == 0)
                        IconButton(
                          tooltip:
                              '${l.remove} ${l.paymentPortion.toLowerCase()} ${position + 1}',
                          icon: const Icon(
                            Icons.delete_outline,
                            color: Colors.red,
                          ),
                          onPressed: () => ref
                              .read(
                                paymentChangeDraftControllerProvider.notifier,
                              )
                              .removeInstallment(position),
                        ),
                    ],
                  ),
                TitleAndSubTitle(
                  title: l.salePaymentDueDate,
                  subTitle: row.dueDate.formatDate(),
                ),
                if (row.changeCents > 0)
                  PaymentMoney(l.paymentCashChange, row.changeCents),
                if (remaining > 0 || index != null || splitIndex != null)
                  _PaymentAllocationEditor(
                    key: ValueKey((index, splitIndex)),
                    methods: methods,
                    initial: index == null ? null : lines[index],
                    remaining: source?.amountCents ?? remaining,
                    source: source,
                    onSubmit: submit,
                    onCancel: reset,
                  ),
                if (lines.isEmpty) Center(child: BaseText(l.noPaymentsAdded)),
                for (final (lineIndex, line) in lines.indexed)
                  if (lineIndex != index)
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(Sizes.p8),
                        child: Wrap(
                          runSpacing: Sizes.p8,
                          spacing: Sizes.p8,
                          alignment: .spaceBetween,
                          runAlignment: .end,
                          crossAxisAlignment: .center,
                          children: [
                            PaymentMoney(
                              names[line.methodId] ?? line.methodId.toString(),
                              line.amountCents,
                            ),
                            PrimaryTextButton(
                              text: l.remove,
                              onPressed: () =>
                                  apply(lines.toList()..removeAt(lineIndex)),
                              color: Colors.red,
                            ),
                            PrimaryTextButton(
                              text: l.edit,
                              onPressed: () {
                                reset();
                                editing.value = lineIndex;
                              },
                            ),
                          ],
                        ),
                      ),
                    ),
              ],
            );
          },
        );
      },
    );
  }
}
