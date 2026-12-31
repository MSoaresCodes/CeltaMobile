import 'package:celta_inventario/commom_widgets/commom_widgets.dart';
import 'package:celta_inventario/constants/constants.dart';
import 'package:celta_inventario/core/domain/entities/entities.dart';
import 'package:celta_inventario/utils/utils.dart';
import 'package:flutter/material.dart';

class ProductSummaryCard extends StatelessWidget {
  final ProductSummaryEntity product;
  final SearchProductKey searchKey;
  final ProductSearchDisplayOptionsEntity? options;
  final bool showInfoButton;
  final int? lastBuyEntranceQuantity;
  final VoidCallback? onTap;
  final Widget? trailing;
  final Widget? bottom;
  const ProductSummaryCard({
    super.key,
    required this.product,
    required this.searchKey,
    this.options,
    this.showInfoButton = true,
    this.lastBuyEntranceQuantity,
    this.onTap,
    this.trailing,
    this.bottom,
  });

  @override
  Widget build(BuildContext context) {
    final text = context.l10n;
    final eans = product.eans?.where((ean) => ean.isNotEmpty).join(', ');
    return Card(
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          InkWell(
            onTap: onTap,
            child: Padding(
              padding: const EdgeInsets.all(Sizes.p8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: .start,
                    children: [
                      Expanded(
                        child: BaseRichText(
                          texts: [
                            if (product.plu?.isNotEmpty ?? false)
                              BaseText.title(
                                '[${product.plu!}] ',
                                color: context.theme.primaryColor,
                              ),
                            BaseText.title(product.name),
                            if (product.packing?.isNotEmpty ?? false)
                              BaseText.title(
                                " (${product.packing!} ${product.packingQuantity?.toString().toBrl(4, true)})",
                                color: context.theme.colorScheme.secondary,
                              ),
                          ],
                        ),
                      ),
                      ?trailing,
                      if (showInfoButton)
                        ProductSearchInfoButton(
                          product: product,
                          searchKey: searchKey,
                          options: options,
                          lastBuyEntranceQuantity: lastBuyEntranceQuantity,
                        ),
                    ],
                  ),
                  if (product.enterpriseName != null)
                    TitleAndSubTitle(
                      title: text.enterprise,
                      subTitle: product.enterpriseName,
                    ),
                  ProductSummaryProperties(
                    product: product,
                    routine: searchKey.routine,
                    options: options,
                  ),
                  if (options?.hideEans != true &&
                      eans != null &&
                      eans.isNotEmpty)
                    TitleAndSubTitle(
                      title: text.eans,
                      subTitle: eans,
                      copyableSubtitle: true,
                    ),
                ],
              ),
            ),
          ),
          ?bottom,
        ],
      ),
    );
  }
}
