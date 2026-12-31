import 'package:celta_inventario/commom_widgets/commom_widgets.dart';
import 'package:celta_inventario/core/domain/entities/entities.dart';
import 'package:celta_inventario/utils/utils.dart';
import 'package:flutter/material.dart';

class ProductSummaryProperties extends StatelessWidget {
  final ProductSummaryEntity product;
  final BsRoutine routine;
  final ProductSearchDisplayOptionsEntity? options;
  final Widget? trailing;
  const ProductSummaryProperties({
    super.key,
    required this.product,
    required this.routine,
    this.options,
    this.trailing,
  });

  @override
  Widget build(BuildContext context) {
    final text = context.l10n;
    final eans = product.eans?.where((ean) => ean.isNotEmpty).join(', ');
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
    final details = <Widget>[
      if (product.enterpriseName != null)
        TitleAndSubTitle(
          title: text.enterprise,
          subTitle: product.enterpriseName,
        ),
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
      if (options?.hideEans != true && eans != null && eans.isNotEmpty)
        TitleAndSubTitle(
          title: text.eans,
          subTitle: eans,
          copyableSubtitle: true,
        ),
    ];
    if (trailing case final action?) {
      final last = details.isEmpty
          ? const SizedBox.shrink()
          : details.removeLast();
      details.add(
        Row(
          children: [
            Expanded(child: last),
            action,
          ],
        ),
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: details,
    );
  }
}
