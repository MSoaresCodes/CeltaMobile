import 'package:celta_inventario/commom_widgets/commom_widgets.dart';
import 'package:celta_inventario/features/process_authorization/domain/entities/entities.dart';
import 'package:celta_inventario/utils/utils.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';

class LucrativityAnalysisTable extends StatelessWidget {
  final ProviderBase<AsyncValue<dynamic>> refreshProvider;
  final List<BSFSaleRequestLucrativityItemEntity> items;
  const LucrativityAnalysisTable({
    super.key,
    required this.refreshProvider,
    required this.items,
  });

  @override
  Widget build(BuildContext context) {
    return ScrollableTable<BSFSaleRequestLucrativityItemEntity>(
      items: items,
      fixFirstColumn: true,
      rowHeight: 45,
      refreshProvider: refreshProvider,
      columns: [
        ScrollableTableColumnSpec<BSFSaleRequestLucrativityItemEntity>(
          headerTitle: context.l10n.product,
          minWidth: 170.0,
          cellBuilder: (item) => BaseRichText(
            texts: [
              BaseText.title(
                item.product.packingPriceLookUp,
                color: context.theme.primaryColor,
              ),
              BaseText.title(
                ' (${item.product.packingName})',
                color: Colors.blue,
              ),
              BaseText.title(' ${item.product.name}'),
            ],
            maxLines: 2,
          ),
          sortValueMapper: (item) => item.product.name,
        ),
        ScrollableTableColumnSpec<BSFSaleRequestLucrativityItemEntity>(
          headerTitle: context.l10n.quantityShort,
          minWidth: 50.0,
          cellBuilder: (item) =>
              BaseText(item.quantity.toString().toBrl(3, true)),
          sortValueMapper: (item) => item.quantity,
          footerCellBuilder: (items) => BaseText(
            items
                .fold<double>(0, (sum, item) => sum + item.quantity)
                .toString()
                .toBrl(2, true),

            fontWeight: FontWeight.bold,
          ),
        ),
        ScrollableTableColumnSpec<BSFSaleRequestLucrativityItemEntity>(
          headerTitle: context.l10n.replacement2,
          isMoney: true,
          minWidth: 95,
          cellBuilder: (item) =>
              BaseText(item.replacementCost.toString().toBrl()),
          sortValueMapper: (item) => item.replacementCost,
          footerCellBuilder: (items) => BaseText(
            items
                .fold<double>(0, (sum, item) => sum + item.replacementCost)
                .toString()
                .toBrl(),
            fontWeight: FontWeight.bold,
          ),
        ),
        ScrollableTableColumnSpec<BSFSaleRequestLucrativityItemEntity>(
          headerTitle: context.l10n.netCost,
          isMoney: true,
          minWidth: 80.0,
          cellBuilder: (item) => BaseText(item.liquidCost.toString().toBrl()),
          sortValueMapper: (item) => item.liquidCost,
          footerCellBuilder: (items) => BaseText(
            items
                .fold<double>(0, (sum, item) => sum + item.liquidCost)
                .toString()
                .toBrl(),
            fontWeight: FontWeight.bold,
          ),
        ),
        ScrollableTableColumnSpec<BSFSaleRequestLucrativityItemEntity>(
          headerTitle: context.l10n.operatingExp,
          isMoney: true,
          minWidth: 80,
          cellBuilder: (item) =>
              BaseText(item.operationalExpense.toString().toBrl(2, true)),
          sortValueMapper: (item) => item.operationalExpense,
          footerCellBuilder: (items) => BaseText(
            items
                .fold<double>(0, (p, e) => p + e.operationalExpense)
                .toString()
                .toBrl(),
            fontWeight: FontWeight.bold,
          ),
        ),
        ScrollableTableColumnSpec<BSFSaleRequestLucrativityItemEntity>(
          headerTitle: context.l10n.tax2,
          isMoney: true,
          minWidth: 80.0,
          cellBuilder: (item) => BaseText(item.taxValue.toString().toBrl()),
          sortValueMapper: (item) => item.taxValue,
          footerCellBuilder: (items) => BaseText(
            items
                .fold<double>(0, (sum, item) => sum + item.taxValue)
                .toString()
                .toBrl(),
            fontWeight: FontWeight.bold,
          ),
        ),
        ScrollableTableColumnSpec<BSFSaleRequestLucrativityItemEntity>(
          headerTitle: context.l10n.revenue,
          isMoney: true,
          minWidth: 115,
          cellBuilder: (item) => BaseText(item.billingValue.toString().toBrl()),
          sortValueMapper: (item) => item.billingValue,
          footerCellBuilder: (items) => BaseText(
            items
                .fold<double>(0, (p, e) => p + e.billingValue)
                .toString()
                .toBrl(),
            fontWeight: FontWeight.bold,
          ),
        ),
        ScrollableTableColumnSpec<BSFSaleRequestLucrativityItemEntity>(
          headerTitle: context.l10n.profit,
          isMoney: true,
          minWidth: 80.0,
          cellBuilder: (item) => BaseText(
            item.profitValue.toString().toBrl(),
            color: item.profitValue > 0 ? Colors.green : Colors.red,
          ),
          sortValueMapper: (item) => item.profitValue,
          footerCellBuilder: (items) {
            final total = items.fold<double>(0, (p, e) => p + e.profitValue);
            return BaseText(
              total.toString().toBrl(),
              fontWeight: FontWeight.bold,
              color: total > 0 ? Colors.green : Colors.red,
            );
          },
        ),
        ScrollableTableColumnSpec<BSFSaleRequestLucrativityItemEntity>(
          headerTitle: context.l10n.margin,
          isPercentage: true,
          minWidth: 80.0,
          cellBuilder: (item) => BaseText(
            item.praticedMargin.toString().toBrl(),
            color: item.praticedMargin > 0 ? Colors.green : Colors.red,
          ),
          sortValueMapper: (item) => item.praticedMargin,
          footerCellBuilder: (items) {
            final avg =
                items.fold<double>(0, (p, e) => p + e.praticedMargin) /
                items.length;
            return BaseText(
              avg.toString().toBrl(),
              fontWeight: FontWeight.bold,
              color: avg > 0 ? Colors.green : Colors.red,
            );
          },
        ),
        ScrollableTableColumnSpec<BSFSaleRequestLucrativityItemEntity>(
          headerTitle: context.l10n.min2,
          isMoney: true,
          minWidth: 80.0,
          cellBuilder: (item) =>
              BaseText(item.unitMinimumSalePrice.toString().toBrl()),
          sortValueMapper: (item) => item.praticedMargin,
        ),
        ScrollableTableColumnSpec<BSFSaleRequestLucrativityItemEntity>(
          headerTitle: context.l10n.unitDiff,
          isMoney: true,
          minWidth: 80.0,
          cellBuilder: (item) =>
              BaseText(item.unitDifference.toString().toBrl()),
          sortValueMapper: (item) => item.unitDifference,
        ),
        ScrollableTableColumnSpec<BSFSaleRequestLucrativityItemEntity>(
          headerTitle: context.l10n.totalDiff,
          isMoney: true,
          minWidth: 80.0,
          cellBuilder: (item) => BaseText(
            item.totalDifference.toString().toBrl(),
            color: item.totalDifference < 0 ? Colors.red : Colors.green,
          ),
          sortValueMapper: (item) => item.totalDifference,
          footerCellBuilder: (items) {
            final totalDifference = items.fold<double>(
              0,
              (p, e) => p + e.totalDifference,
            );
            return BaseText(
              totalDifference.toString().toBrl(),
              fontWeight: FontWeight.bold,
              color: totalDifference < 0 ? Colors.red : null,
            );
          },
        ),
      ],
    );
  }
}
