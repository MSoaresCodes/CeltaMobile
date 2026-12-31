import 'package:celta_inventario/core/domain/entities/entities.dart';

extension ProductInfoAccess on ProductSummaryEntity {
  ProductDetailAvailabilityEntity availableInfo(
    BsRoutine routine, {
    ProductSearchDisplayOptionsEntity? options,
    ProductSearchPermissionsEntity? detailPermissions,
    int? historyCount,
  }) {
    final eligible = eligibleDetails;
    if (eligible == null ||
        identity.productCode == null ||
        options?.hideInfo == true ||
        routine == BsRoutine.goodsReceiving ||
        routine == BsRoutine.researchOfPrice) {
      return const ProductDetailAvailabilityEntity();
    }
    final access = detailPermissions ?? permissions;
    return ProductDetailAvailabilityEntity(
      prices:
          eligible.prices &&
          permissions.canViewPrices &&
          access.canViewPrices &&
          options?.hidePrice != true,
      costs:
          eligible.costs &&
          permissions.canViewCosts &&
          access.canViewCosts &&
          options?.hideCost != true,
      margins:
          eligible.margins &&
          permissions.canViewMargins &&
          access.canViewMargins &&
          options?.hidePrice != true &&
          options?.hideCost != true,
      stocks:
          eligible.stocks &&
          permissions.canViewStocks &&
          access.canViewStocks &&
          options?.hideStock != true,
      addresses:
          eligible.addresses &&
          permissions.canViewAddresses &&
          access.canViewAddresses &&
          options?.hideStock != true,
      purchaseHistory:
          eligible.purchaseHistory &&
          permissions.canViewPurchaseHistory &&
          access.canViewPurchaseHistory &&
          historyCount != 0,
    );
  }
}
