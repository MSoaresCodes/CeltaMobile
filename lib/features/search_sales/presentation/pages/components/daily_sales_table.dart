import 'package:celta_inventario/commom_widgets/commom_widgets.dart';
import 'package:celta_inventario/constants/constants.dart';
import 'package:celta_inventario/features/search_sales/domain/entities/entities.dart';
import 'package:celta_inventario/utils/utils.dart';
import 'package:flutter/material.dart';
import 'package:hooks_riverpod/misc.dart';
import 'package:riverpod/riverpod.dart';

class DailySalesTable extends StatelessWidget {
  final List<SaleMovementItemEntity> items;
  final ValueChanged<SaleMovementItemEntity>? onSaleSelected;
  final ProviderBase<AsyncValue<dynamic>> refreshProvider;

  const DailySalesTable({
    super.key,
    required this.items,
    this.onSaleSelected,
    required this.refreshProvider,
  });

  @override
  Widget build(BuildContext context) {
    return ScrollableTable<SaleMovementItemEntity>(
      items: items,
      fixFirstColumn: true,
      onTapRow: onSaleSelected,
      refreshProvider: refreshProvider, //TODO test refreshing on a cell phone
      columns: [
        ScrollableTableColumnSpec(
          headerTitle: context.l10n.document,
          minWidth: Sizes.p100,
          cellBuilder: (sale) => BaseText(sale.documentNumber ?? '—'),
          footerCellBuilder: (items) => BaseText(
            "${items.length.toString()} ${items.length == 1 ? context.l10n.sale : context.l10n.sales.toLowerCase()}",
          ),
        ),
        ScrollableTableColumnSpec(
          headerTitle: context.l10n.saleBillingTime,
          minWidth: Sizes.p80,
          cellBuilder: (sale) {
            final billing = sale.dateHourOfBilling;
            return Center(
              child: BaseText(
                billing == null ? '—' : billing.formatDate(.ddMMyyyyHHmm),
                textAlign: .center,
              ),
            );
          },
        ),
        ScrollableTableColumnSpec(
          headerTitle: context.l10n.saleCashRegister,
          minWidth: Sizes.p80,
          cellBuilder: (sale) => BaseText(sale.cashierNumber ?? '—'),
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
