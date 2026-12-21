part of '../payment_financial_page.dart';

class _PaymentInstallments extends ConsumerWidget {
  const _PaymentInstallments();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final state = ref.watch(paymentChangeDraftControllerProvider)!;
    final group = state.activeGroup!;

    final methods = ref
        .watch(paymentChangeContextControllerProvider)
        .requireValue
        .context
        .installmentPaymentMethods;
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
              .editSchedule(
                annulDefaultMethodId: true,
                portions: [
                  for (final (i, item) in group.portions.indexed)
                    if (i == position)
                      row.withAllocations(allocations)
                    else if (group.defaultMethodId != null &&
                        item.remainingCents > 0)
                      item.withAllocations(
                        item.effectiveAllocations(group.defaultMethodId),
                      )
                    else
                      item,
                ],
              );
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
                  PaymentMoney(
                    '${l.paymentPortion} ${position + 1}',
                    row.amountCents,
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
                for (final (index, line) in lines.indexed)
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(Sizes.p12),
                      child: Column(
                        children: [
                          PaymentMoney(
                            names[line.methodId] ?? line.methodId.toString(),
                            line.amountCents,
                          ),
                          Wrap(
                            children: [
                              PrimaryTextButton(
                                text: l.edit,
                                onPressed: () {
                                  reset();
                                  editing.value = index;
                                },
                              ),
                              if (remaining == 0 &&
                                  line.amountCents > 1 &&
                                  methods.any((m) => m.id != line.methodId))
                                PrimaryTextButton(
                                  text: l.paymentAddMethod,
                                  onPressed: () {
                                    reset();
                                    splitting.value = index;
                                  },
                                ),
                              PrimaryTextButton(
                                text: l.remove,
                                onPressed: () =>
                                    apply(lines.toList()..removeAt(index)),
                              ),
                            ],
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
