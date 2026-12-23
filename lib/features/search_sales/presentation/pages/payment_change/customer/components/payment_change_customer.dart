part of '../payment_change_customer_page.dart';

class _PaymentChangeCustomer extends ConsumerWidget {
  final BSFCustomerEntity customer;
  final void Function(int customerId, int? covenantId) onSelected;

  const _PaymentChangeCustomer({
    super.key,
    required this.customer,
    required this.onSelected,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final id = customer.code;
    if (id == null || id <= 0) return const SizedBox.shrink();
    final covenants = (customer.covenants ?? []).where(
      (covenant) =>
          (covenant.code ?? 0) > 0 &&
          covenant.isFired != true &&
          (covenant.saleBlockade?.allowSale ?? true),
    );
    return Card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          BaseListTile(
            title: BaseRichText(
              texts: [
                BaseText(
                  customer.name ?? customer.nameReduced ?? id.toString(),
                ),
                if (customer.personalizedCode?.isNotEmpty ?? false)
                  BaseText(
                    ' (${customer.personalizedCode.toString()})',
                    fontStyle: .italic,
                  ),
              ],
            ),
            onTap: () => onSelected(id, null),
          ),
          if (covenants.isNotEmpty)
            Padding(
              padding: const EdgeInsets.all(Sizes.p8),
              child: Wrap(
                spacing: Sizes.p8,
                children: [
                  for (final covenant in covenants)
                    ActionChip(
                      label: BaseText(covenant.name),
                      onPressed: () => onSelected(id, covenant.code),
                    ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
