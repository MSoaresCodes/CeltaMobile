import 'package:celta_inventario/core/domain/entities/entities.dart';

extension ProductPriceVisibility on ProductPricesEntity {
  bool hasRetail(bool showMargins) =>
      retailPracticedPrice != null ||
      retailSalePrice != null ||
      retailOfferPrice != null ||
      (showMargins &&
          (retailMinimumPrice != null || retailSuggestionPrice != null));

  bool hasWholesale(bool showMargins) =>
      wholePracticedPrice != null ||
      wholeSalePrice != null ||
      wholeOfferPrice != null ||
      minimumWholeQuantity != null ||
      (showMargins &&
          (wholeMinimumPrice != null || wholeSuggestionPrice != null));

  bool hasECommerce(bool showMargins) =>
      eCommercePracticedPrice != null ||
      eCommerceSalePrice != null ||
      eCommerceOfferPrice != null ||
      (showMargins &&
          (eCommerceMinimumPrice != null || eCommerceSuggestionPrice != null));
}
