part of '../payment_financial_page.dart';

class _PaymentGroupView extends ConsumerWidget {
  const _PaymentGroupView({required this.slivers, required this.onCancel});

  final List<Widget> slivers;
  final VoidCallback onCancel;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(paymentChangeDraftControllerProvider)!;
    final groups = state.draft.groups;
    final index = state.activePosition!.code;
    final l = context.l10n;
    String label(int position) =>
        groups[position].representation == PaymentChangeRepresentation.fiscal
        ? l.paymentWithoutRepresentation
        : l.paymentWithRepresentation;
    return CustomScrollView(
      key: ValueKey(groups[index].representation),
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      slivers: [
        if (groups.length > 1)
          SliverToBoxAdapter(
            child: Row(
              children: [
                Expanded(child: BaseText.titleMedium(label(index))),
                BaseText('${index + 1}/${groups.length}'),
              ],
            ),
          ),
        ...slivers,
        if (index > 0)
          SliverToBoxAdapter(
            child: PrimaryTextButton(
              text: label(index - 1),
              onPressed: () => ref
                  .read(paymentChangeDraftControllerProvider.notifier)
                  .openGroup(.first),
            ),
          ),
        SliverToBoxAdapter(
          child: PrimaryTextButton(
            color: context.theme.colorScheme.error,
            text: l.cancel,
            onPressed: onCancel,
          ),
        ),
        gapSliverH12,
      ],
    );
  }
}
