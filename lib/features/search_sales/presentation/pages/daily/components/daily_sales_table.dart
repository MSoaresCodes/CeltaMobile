import 'package:celta_inventario/commom_widgets/commom_widgets.dart';
import 'package:celta_inventario/constants/constants.dart';
import 'package:celta_inventario/features/search_sales/domain/entities/entities.dart';
import 'package:celta_inventario/utils/utils.dart';
import 'package:flutter/material.dart';
import 'package:hooks_riverpod/misc.dart';
import 'package:riverpod/riverpod.dart';

class DailySalesTable extends StatelessWidget {
  final List<SaleMovementItemEntity> items;
  final int actualPage;
  final int totalPages;
  final ValueChanged<SaleMovementItemEntity>? onSaleSelected;
  final ProviderBase<AsyncValue<dynamic>> refreshProvider;

  const DailySalesTable({
    super.key,
    required this.items,
    required this.actualPage,
    required this.totalPages,
    this.onSaleSelected,
    required this.refreshProvider,
  });

  @override
  Widget build(BuildContext context) {
    return ScrollableTable<SaleMovementItemEntity>(
      items: items,
      fixFirstColumn: true,
      footerHeight: totalPages > 1
          ? MediaQuery.textScalerOf(context).scale(Sizes.p64)
          : Sizes.p40,
      onTapRow: onSaleSelected,
      refreshProvider: refreshProvider, //TODO test refreshing on a cell phone
      columns: [
        ScrollableTableColumnSpec(
          headerTitle: context.l10n.document,
          minWidth: Sizes.p100,
          sortValueMapper: (sale) => sale.documentNumber?.toInt() ?? 0,
          cellBuilder: (sale) => BaseText(sale.documentNumber ?? '—'),
          footerCellBuilder: (items) {
            final salesCount = BaseText(
              "${items.length.toString()} ${items.length == 1 ? context.l10n.sale : context.l10n.sales.toLowerCase()}",
            );
            if (totalPages <= 1) return salesCount;

            return Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                BaseText.caption(
                  '${context.l10n.page} ($actualPage / $totalPages)',
                ),
                salesCount,
              ],
            );
          },
        ),
        ScrollableTableColumnSpec(
          headerTitle: context.l10n.saleBillingTime,
          minWidth: Sizes.p80,
          sortValueMapper: (sale) =>
              sale.dateHourOfBilling?.microsecondsSinceEpoch ??
              double.negativeInfinity,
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
          sortValueMapper: (sale) => sale.cashierNumber?.toInt() ?? 0,
          cellBuilder: (sale) => BaseText(sale.cashierNumber ?? '—'),
        ),
        ScrollableTableColumnSpec(
          headerTitle: context.l10n.netTotal,
          minWidth: Sizes.p120,
          isMoney: true,
          sortValueMapper: (sale) =>
              sale.totalLiquid ?? double.negativeInfinity,
          cellBuilder: (sale) =>
              BaseText(sale.totalLiquid?.toString().toBrl() ?? '—'),
          footerCellBuilder: (items) => BaseRichText(
            texts: [
              BaseText.caption('R\$ '),
              BaseText(
                items
                    .fold(0.0, (a, b) => a + (b.totalLiquid ?? 0))
                    .toString()
                    .toBrl(),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
