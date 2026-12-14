import 'package:celta_inventario/commom_widgets/commom_widgets.dart';
import 'package:celta_inventario/constants/constants.dart';
import 'package:celta_inventario/features/search_sales/domain/entities/entities.dart';
import 'package:celta_inventario/utils/utils.dart';
import 'package:flutter/material.dart';

class DailySalesTable extends StatelessWidget {
  final List<SaleMovementItemEntity> items;
  final ValueChanged<SaleMovementItemEntity>? onSaleSelected;

  const DailySalesTable({super.key, required this.items, this.onSaleSelected});

  @override
  Widget build(BuildContext context) {
    return ScrollableTable<SaleMovementItemEntity>(
      items: items,
      fixFirstColumn: true,
      onTapRow: onSaleSelected,
      columns: [
        ScrollableTableColumnSpec(
          headerTitle: context.l10n.document,
          minWidth: Sizes.p100,
          cellBuilder: (sale) => BaseText(sale.documentNumber ?? '—'),
        ),
        ScrollableTableColumnSpec(
          headerTitle: context.l10n.saleBillingTime,
          minWidth: Sizes.p80,
          cellBuilder: (sale) {
            final billing = sale.dateHourOfBilling;
            return BaseText(
              billing == null ? '—' : billing.formatDate(.ddMMyyyyHHmm),
            );
          },
        ),
        ScrollableTableColumnSpec(
          headerTitle: context.l10n.saleCashRegister,
          minWidth: Sizes.p80,
          cellBuilder: (sale) => BaseText(sale.cashierNumber ?? '—'),
        ),
        ScrollableTableColumnSpec(
          headerTitle: context.l10n.saleStatus,
          minWidth: Sizes.p120,
          cellBuilder: (sale) => BaseText(switch (sale.isCancelled) {
            true => context.l10n.saleCancelled,
            false => context.l10n.saleNotCancelled,
            null => '—',
          }),
        ),
        ScrollableTableColumnSpec(
          headerTitle: context.l10n.netTotal,
          minWidth: Sizes.p120,
          isMoney: true,
          cellBuilder: (sale) =>
              BaseText(sale.totalLiquid?.toString().toBrl() ?? '—'),
        ),
      ],
    );
  }
}
