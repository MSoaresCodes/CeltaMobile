import 'package:celta_inventario/commom_widgets/commom_widgets.dart';
import 'package:celta_inventario/constants/constants.dart';
import 'package:celta_inventario/features/search_sales/domain/entities/entities.dart';
import 'package:celta_inventario/utils/extensions/extensions.dart';
import 'package:flutter/material.dart';

class SaleMovementProducts extends StatelessWidget {
  const SaleMovementProducts({super.key, required this.sale});
  final SaleMovementItemEntity sale;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    sale.products?.sort((a, b) => a.product!.name!.compareTo(b.product!.name!));

    return SliverList.builder(
      itemCount: sale.products?.length,
      itemBuilder: (context, index) {
        final product = sale.products![index];
        return Card(
          child: Padding(
            padding: const EdgeInsets.all(Sizes.p8),
            child: Column(
              crossAxisAlignment: .start,
              children: [
                BaseRichText(
                  textAlign: .start,
                  texts: [
                    if (product.product?.plu case final plu?)
                      BaseText.title(
                        '[$plu] ',
                        color: context.theme.primaryColor,
                      ),
                    if (product.product?.name case final name?)
                      BaseText.title('$name '),
                    if ((product.product?.packingAbbreviation?.isNotEmpty ??
                            false) &&
                        product.product?.packingQuantity != null)
                      BaseText.title(
                        '(${product.product!.packingAbbreviation} ${product.product!.packingQuantity.toString().toBrl(3, true)})',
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
                      value: product.quantity.toString().toBrl(3, true),
                    ),
                    _ProductInfoLine(
                      title: l10n.price,
                      columnCrossAlignment: .center,
                      value: product.unitValue.toString().toBrl(),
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
                      value: product.totalLiquid.toString().toBrl(),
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
