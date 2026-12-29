import 'package:celta_inventario/commom_widgets/commom_widgets.dart';
import 'package:celta_inventario/constants/constants.dart';
import 'package:celta_inventario/features/search_sales/domain/entities/entities.dart';
import 'package:celta_inventario/utils/extensions/extensions.dart';
import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';

class SaleMovementProducts extends HookWidget {
  const SaleMovementProducts({super.key, required this.sale});
  final SaleMovementItemEntity sale;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final products = useMemoized(() {
      final rows = [...?sale.products];
      rows.sort(
        (a, b) => (a.product?.name ?? '').compareTo(b.product?.name ?? ''),
      );
      return rows;
    }, [sale.products]);

    return SliverList.builder(
      itemCount: products.length,
      itemBuilder: (context, index) {
        final product = products[index];
        final details = product.product;
        final packing = details?.packingAbbreviation;
        final quantity = details?.packingQuantity;
        return Card(
          child: Padding(
            padding: const EdgeInsets.all(Sizes.p8),
            child: Column(
              crossAxisAlignment: .start,
              children: [
                BaseRichText(
                  textAlign: .start,
                  texts: [
                    if (details?.plu case final plu?)
                      BaseText.title(
                        '[$plu] ',
                        color: context.theme.primaryColor,
                      ),
                    BaseText.title(details?.name ?? '—'),
                    if (packing != null &&
                        packing.isNotEmpty &&
                        quantity != null)
                      BaseText.title(
                        ' ($packing ${quantity.toString().toBrl(3, true)})',
                        color: context.theme.colorScheme.secondary,
                      ),
                  ],
                ),
                Row(
                  mainAxisAlignment: .spaceBetween,
                  children: [
                    _ProductInfoLine(
                      title: l10n.quantityShort,
                      columnCrossAlignment: .start,
                      value: product.quantity?.toString().toBrl(3, true) ?? '—',
                    ),
                    _ProductInfoLine(
                      title: l10n.price,
                      columnCrossAlignment: .center,
                      value: product.unitValue?.toString().toBrl() ?? '—',
                      isPrice: true,
                    ),
                    if ((product.totalDiscounts ?? 0) > 0)
                      _ProductInfoLine(
                        title: l10n.discount,
                        columnCrossAlignment: .center,
                        value: product.totalDiscounts.toString().toBrl(),
                        isPrice: true,
                      ),
                    _ProductInfoLine(
                      columnCrossAlignment: .end,
                      title: l10n.total,
                      value: product.totalLiquid?.toString().toBrl() ?? '—',
                      isPrice: true,
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _ProductInfoLine extends StatelessWidget {
  const _ProductInfoLine({
    required this.title,
    required this.value,
    required this.columnCrossAlignment,
    this.isPrice = false,
  });
  final String title;
  final String value;
  final bool isPrice;
  final CrossAxisAlignment columnCrossAlignment;

  @override
  Widget build(BuildContext context) {
    return Flexible(
      child: Column(
        crossAxisAlignment: columnCrossAlignment,
        children: [
          FittedBox(
            child: Row(
              mainAxisAlignment: switch (columnCrossAlignment) {
                .end => .end,
                .start => .start,
                _ => .center,
              },
              children: [
                BaseText.title(title, color: context.theme.disabledColor),
                if (isPrice)
                  BaseText.caption(
                    ' R\$',
                    color: context.theme.disabledColor,
                    fontWeight: .bold,
                  ),
              ],
            ),
          ),
          BaseText(value),
        ],
      ),
    );
  }
}
