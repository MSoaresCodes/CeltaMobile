import 'package:celta_inventario/commom_widgets/commom_widgets.dart';
import 'package:celta_inventario/core/domain/entities/entities.dart';
import 'package:celta_inventario/utils/utils.dart';
import 'package:flutter/material.dart';

class ProductSummaryProperties extends StatelessWidget {
  final ProductSummaryEntity product;
  final BsRoutine routine;
  final ProductSearchDisplayOptionsEntity? options;
  const ProductSummaryProperties({
    super.key,
    required this.product,
    required this.routine,
    this.options,
  });

  @override
  Widget build(BuildContext context) {
    final text = context.l10n;
    final access = product.permissions;
    final prices = access.canViewPrices && options?.hidePrice != true;
    final price = routine == BsRoutine.transferRequest
        ? product.value
        : product.retailPracticedPrice ?? product.value;
    final showPrice =
        prices &&
        !const [
          BsRoutine.adjustStock,
          BsRoutine.buyRequest,
          BsRoutine.buyQuotation,
          BsRoutine.goodsReceiving,
          BsRoutine.researchOfPrice,
        ].contains(routine);
    final showWholesalePrice =
        prices &&
        options?.hideWholesale != true &&
        product.wholePracticedPrice != null &&
        !const [
          BsRoutine.adjustSalePrice,
          BsRoutine.adjustStock,
          BsRoutine.buyQuotation,
          BsRoutine.researchOfPrice,
          BsRoutine.priceConference,
        ].contains(routine);
    final showReplacementCost =
        access.canViewCosts &&
        options?.hideCost != true &&
        !const [
          BsRoutine.adjustStock,
          BsRoutine.buyQuotation,
          BsRoutine.goodsReceiving,
          BsRoutine.researchOfPrice,
          BsRoutine.transferRequest,
        ].contains(routine);
    final showStocks =
        access.canViewStocks &&
        options?.hideStock != true &&
        !const [
          BsRoutine.adjustSalePrice,
          BsRoutine.buyQuotation,
          BsRoutine.goodsReceiving,
          BsRoutine.researchOfPrice,
        ].contains(routine);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (showPrice)
          TitleAndSubTitle(
            title: text.pricePrefix,
            subTitle: price,
            subTitleIsPrice: true,
            emptyMessage: price == null ? text.noPrice : null,
          ),
        if (showWholesalePrice) ...[
          TitleAndSubTitle(
            title: text.wholesalePriceLabel,
            subTitle: product.wholePracticedPrice,
            subTitleIsPrice: true,
          ),
          if (product.minimumWholeQuantity != null)
            TitleAndSubTitle(
              title: text.minimumWholesaleQuantity,
              subTitle: product.minimumWholeQuantity,
            ),
        ],
        if (showReplacementCost)
          TitleAndSubTitle(
            title: text.replacementCostPrefix,
            subTitle: product.replacementCost,
            subTitleIsPrice: true,
            emptyMessage: product.replacementCost == null
                ? text.noReplacementCost
                : null,
          ),
        if (showStocks) ...[
          TitleAndSubTitle(
            title: text.currentStockPrefix,
            subTitle: product.currentStock,
            emptyMessage: product.currentStock == null
                ? text.noCurrentStock
                : null,
          ),
          TitleAndSubTitle(
            title: text.availableForSale,
            subTitle: product.saleStock,
            emptyMessage: product.saleStock == null
                ? text.noAvailableQuantityForSale
                : null,
          ),
        ],
      ],
    );
  }
}
