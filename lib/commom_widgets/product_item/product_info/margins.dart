import 'package:celta_inventario/commom_widgets/commom_widgets.dart';
import 'package:celta_inventario/constants/constants.dart';
import 'package:celta_inventario/utils/utils.dart';
import 'package:flutter/material.dart';

class Margins extends StatelessWidget {
  const Margins({super.key, required this.widget});

  final ProductInfoModal widget;

  @override
  Widget build(BuildContext context) {
    return ResponsiveScrollableWidget(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          BaseText.headline(context.l10n.margins, textAlign: TextAlign.center),
          gapH8,
          if (widget.product.PriceCost?.RetailMargin != null &&
              widget.product.PriceCost?.RetailMargin != -1)
            TitleAndSubTitle(
              title: context.l10n.retailPrefix,
              subTitle: widget.product.PriceCost?.RetailMargin,
              subTitleIsPercentage: true,
            ),
          if (widget.product.PriceCost?.RetailMinimumMargin != null &&
              widget.product.PriceCost?.RetailMinimumMargin != -1)
            TitleAndSubTitle(
              title: context.l10n.minimumRetailPrefix,
              subTitle: widget.product.PriceCost?.RetailMinimumMargin,
              subTitleIsPercentage: true,
            ),
          if (widget.product.PriceCost?.RetailOfferMargin != null &&
              widget.product.PriceCost?.RetailOfferMargin != -1)
            TitleAndSubTitle(
              title: context.l10n.minimumRetailOfferPrefix,
              subTitle: widget.product.PriceCost?.RetailOfferMargin,
              subTitleIsPercentage: true,
            ),
          if (widget.product.PriceCost?.WholeMargin != null &&
              widget.product.PriceCost?.WholeMargin != -1)
            TitleAndSubTitle(
              title: context.l10n.wholesale,
              subTitle: widget.product.PriceCost?.WholeMargin,
              subTitleIsPercentage: true,
            ),
          if (widget.product.PriceCost?.WholeMinimumMargin != null &&
              widget.product.PriceCost?.WholeMinimumMargin != -1)
            TitleAndSubTitle(
              title: context.l10n.minimumWholesalePrefix,
              subTitle: widget.product.PriceCost?.WholeMinimumMargin,
              subTitleIsPercentage: true,
            ),
          if (widget.product.PriceCost?.WholeOfferMargin != null &&
              widget.product.PriceCost?.WholeOfferMargin != -1)
            TitleAndSubTitle(
              title: context.l10n.wholesaleOfferPrefix,
              subTitle: widget.product.PriceCost?.WholeOfferMargin,
              subTitleIsPercentage: true,
            ),
          if (widget.product.PriceCost?.ECommerceMargin != null &&
              widget.product.PriceCost?.ECommerceMargin != -1)
            TitleAndSubTitle(
              title: context.l10n.eCommerce,
              subTitle: widget.product.PriceCost?.ECommerceMargin,
              subTitleIsPercentage: true,
            ),
          if (widget.product.PriceCost?.ECommerceMinimumMargin != null &&
              widget.product.PriceCost?.ECommerceMinimumMargin != -1)
            TitleAndSubTitle(
              title: context.l10n.minimumEcommercePrefix,
              subTitle: widget.product.PriceCost?.ECommerceMinimumMargin,
              subTitleIsPercentage: true,
            ),
          if (widget.product.PriceCost?.ECommerceOfferMargin != null &&
              widget.product.PriceCost?.ECommerceOfferMargin != -1)
            TitleAndSubTitle(
              title: context.l10n.minimumEcommerceOfferPrefix,
              subTitle: widget.product.PriceCost?.ECommerceOfferMargin,
              subTitleIsPercentage: true,
            ),
        ],
      ),
    );
  }
}
