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
        (s) => s.requireValue.eligibleMethodsFor(group),
      ),
    );
    return SliverList.builder(
      itemCount: group.portions.length,
      itemBuilder: (context, position) {
        final row = group.portions[position];
        final lines = row.effectiveAllocations(group.defaultMethodId);
        final remaining =
            row.paymentTotalCents -
            row.allocatedCents -
            (group.defaultMethodId == null ? 0 : row.remainingCents);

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
              .updateAllocations(row, allocations);
        }

        return HookBuilder(
          key: ObjectKey(row),
          builder: (context) {
            final editing = useState<int?>(null);

            final index = editing.value;
            void submit(PaymentChangeAllocationEntity result) {
              final next = lines.toList();
              if (index == null) {
                next.add(result);
              } else {
                next[index] = result;
              }
              editing.value = null;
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
                      if (group.canRemoveInstallment(row))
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
                if (remaining > 0 || index != null)
                  _PaymentAllocationEditor(
                    key: ValueKey(index),
                    methods: methods,
                    initial: index == null ? null : lines[index],
                    remaining: remaining,
                    onSubmit: submit,
                    onCancel: () => editing.value = null,
                  ),
                if (lines.isEmpty) Center(child: BaseText(l.noPaymentsAdded)),
                for (final (lineIndex, line) in lines.indexed)
                  if (lineIndex != index)
                    _PaymentAllocationCard(
                      line: line,
                      methods: methods,
                      onRemove: () =>
                          apply(lines.toList()..removeAt(lineIndex)),
                      onEdit: () => editing.value = lineIndex,
                    ),
              ],
            );
          },
        );
      },
    );
  }
}

class _PaymentAllocationCard extends StatelessWidget {
  const _PaymentAllocationCard({
    required this.line,
    required this.methods,
    required this.onRemove,
    required this.onEdit,
  });

  final PaymentChangeAllocationEntity line;
  final List<PaymentChangeReplacementMethodEntity> methods;
  final VoidCallback onRemove;
  final VoidCallback onEdit;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final method = methods
        .where((item) => item.id == line.methodId)
        .firstOrNull;
    return Card(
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
              method?.description ??
                  line.methodDescription ??
                  line.methodId.toString(),
              line.amountCents,
            ),
            if (method == null) PaymentErrorText(l.paymentCheckMethod),
            PrimaryTextButton(
              text: l.remove,
              onPressed: onRemove,
              color: Colors.red,
            ),
            PrimaryTextButton(text: l.edit, onPressed: onEdit),
          ],
        ),
      ),
    );
  }
}
