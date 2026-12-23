part of '../payment_change_customer_page.dart';

class _PaymentChangeInternalCustomer extends ConsumerWidget {
  final void Function(int customerId, int? covenantId) onSelected;

  const _PaymentChangeInternalCustomer({super.key, required this.onSelected});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final provider = consumerCustomerStateControllerProvider;

    return AsyncValueWidget(
      value: ref.watch(provider),
      tryAgain: () => ref.invalidate(provider),
      data: (internalCustomer) {
        if (internalCustomer == null) {
          return Center(
            child: Column(
              mainAxisAlignment: .center,
              children: [
                BaseText.error(context.l10n.internalCustomerNotFound),
                gapH12,
                PrimaryTextButton(
                  text: context.l10n.tryAgain,
                  onPressed: () => ref.invalidate(provider),
                ),
              ],
            ),
          );
        }

        return Card(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              BaseListTile(
                title: BaseText(
                  internalCustomer.name ??
                      internalCustomer.nameReduced ??
                      context.l10n.internalCustomer,
                ),
                onTap: () => onSelected(internalCustomer.code!, null),
              ),
            ],
          ),
        );
      },
    );
  }
}
