import 'package:celta_inventario/commom_widgets/commom_widgets.dart';
import 'package:celta_inventario/core/domain/entities/entities.dart';
import 'package:celta_inventario/utils/utils.dart';
import 'package:flutter/material.dart';

class ProductDetailMargins extends StatelessWidget {
  final ProductMarginsEntity margins;
  final bool hideWholesale;
  const ProductDetailMargins({
    super.key,
    required this.margins,
    required this.hideWholesale,
  });
  @override
  Widget build(BuildContext context) {
    final text = context.l10n;
    return ProductDetailAmounts(
      percentage: true,
      values: {
        text.retailPrefix: margins.retailMargin,
        text.minimumRetailPrefix: margins.retailMinimumMargin,
        text.minimumRetailOfferPrefix: margins.retailOfferMargin,
        if (!hideWholesale) ...{
          text.wholesale: margins.wholeMargin,
          text.minimumWholesalePrefix: margins.wholeMinimumMargin,
          text.wholesaleOfferPrefix: margins.wholeOfferMargin,
        },
        text.eCommerce: margins.eCommerceMargin,
        text.minimumEcommercePrefix: margins.eCommerceMinimumMargin,
        text.minimumEcommerceOfferPrefix: margins.eCommerceOfferMargin,
      },
    );
  }
}
