import 'package:celta_inventario/commom_widgets/commom_widgets.dart';
import 'package:celta_inventario/core/domain/entities/entities.dart';
import 'package:celta_inventario/core/presentation/extensions/extensions.dart';
import 'package:celta_inventario/utils/utils.dart';
import 'package:flutter/material.dart';

class ProductDetailPrices extends StatelessWidget {
  final ProductPricesEntity? prices;
  final List<ProductPriceTypeEntity>? priceTypes;
  final bool showMargins, hideWholesale;
  const ProductDetailPrices({
    super.key,
    required this.prices,
    required this.priceTypes,
    required this.showMargins,
    required this.hideWholesale,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final p = prices;
    final groups = [
      if (p != null) ...[
        if (p.hasRetail(showMargins))
          ProductDetailPriceGroup(
            title: l10n.retail,
            practiced: p.retailPracticedPrice,
            sale: p.retailSalePrice,
            offer: p.retailOfferPrice,
            minimum: showMargins ? p.retailMinimumPrice : null,
            suggested: showMargins ? p.retailSuggestionPrice : null,
          ),
        if (!hideWholesale && p.hasWholesale(showMargins))
          ProductDetailPriceGroup(
            title: l10n.wholesale,
            practiced: p.wholePracticedPrice,
            sale: p.wholeSalePrice,
            offer: p.wholeOfferPrice,
            minimum: showMargins ? p.wholeMinimumPrice : null,
            suggested: showMargins ? p.wholeSuggestionPrice : null,
            quantity: p.minimumWholeQuantity,
          ),
        if (p.hasECommerce(showMargins))
          ProductDetailPriceGroup(
            title: l10n.eCommerce,
            practiced: p.eCommercePracticedPrice,
            sale: p.eCommerceSalePrice,
            offer: p.eCommerceOfferPrice,
            minimum: showMargins ? p.eCommerceMinimumPrice : null,
            suggested: showMargins ? p.eCommerceSuggestionPrice : null,
          ),
      ],
      for (final price in priceTypes ?? const <ProductPriceTypeEntity>[])
        if (price.isAllowedToUser)
          ProductDetailPriceGroup(
            title: price.name,
            sale: price.salePrice,
            offer: price.allowsOffer ? price.offerPrice : null,
            minimum: showMargins ? price.minimumPrice : null,
            suggested: showMargins ? price.suggestionPrice : null,
            quantity: price.effectiveMinimumQuantity.toDouble(),
          ),
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final (index, group) in groups.indexed) ...[
          if (index > 0) const Divider(),
          group,
        ],
      ],
    );
  }
}
