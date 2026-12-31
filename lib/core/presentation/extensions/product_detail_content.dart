import 'package:celta_inventario/core/domain/entities/entities.dart';
import 'package:celta_inventario/core/presentation/extensions/extensions.dart'
    show ProductPriceVisibility;

extension ProductDetailContent on ProductDetailsEntity {
  bool hasPrices({required bool showMargins, required bool hideWholesale}) {
    final p = prices;
    return (p != null &&
            (p.hasRetail(showMargins) ||
                (!hideWholesale && p.hasWholesale(showMargins)) ||
                p.hasECommerce(showMargins))) ||
        priceTypes?.any((price) => price.isAllowedToUser) == true;
  }

  bool get hasAddresses =>
      storageAreaAddress?.trim().isNotEmpty == true ||
      stockByEnterpriseAssociateds?.isNotEmpty == true;

  bool get hasCosts {
    final c = costs;
    return c != null &&
        (c.liquidCost != null ||
            c.liquidCostMidle != null ||
            c.fiscalCost != null ||
            c.fiscalLiquidCost != null ||
            c.operationalCost != null ||
            c.realCost != null ||
            c.realLiquidCost != null ||
            c.replacementCost != null ||
            c.replacementCostMidle != null);
  }

  bool hasMargins({required bool hideWholesale}) {
    final m = margins;
    return m != null &&
        (m.retailMargin != null ||
            m.retailMinimumMargin != null ||
            m.retailOfferMargin != null ||
            m.eCommerceMargin != null ||
            m.eCommerceMinimumMargin != null ||
            m.eCommerceOfferMargin != null ||
            (!hideWholesale &&
                (m.wholeMargin != null ||
                    m.wholeMinimumMargin != null ||
                    m.wholeOfferMargin != null)));
  }
}
