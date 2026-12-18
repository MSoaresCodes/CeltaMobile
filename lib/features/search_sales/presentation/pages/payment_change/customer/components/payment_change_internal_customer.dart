part of '../payment_change_customer_page.dart';

class _PaymentChangeInternalCustomer extends StatelessWidget {
  final BSFCustomerEntity customer; //TODO remove this parameter
  final void Function(int customerId, int? covenantId) onSelected;

  const _PaymentChangeInternalCustomer({
    super.key,
    required this.customer,
    required this.onSelected,
  });

  @override
  Widget build(BuildContext context) {
    final id = customer.code;
    if (id == null || id <= 0) return const SizedBox.shrink();
    final covenants = (customer.covenants ?? []).where(
      (covenant) =>
          (covenant.code ?? 0) > 0 &&
          covenant.isFired != true &&
          (covenant.saleBlockade?.allowSale ?? true) &&
          (covenant.dismissalDate?.isBefore(DateTime(2)) ?? true),
    );
    return Card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          BaseListTile(
            title: BaseText(
              customer.name ?? customer.nameReduced ?? id.toString(),
            ),
            subtitle: BaseText(id.toString()),
            onTap: () => onSelected(id, null),
          ),
          if (covenants.isNotEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Wrap(
                spacing: 8,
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
