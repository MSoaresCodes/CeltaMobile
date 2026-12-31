import 'package:celta_inventario/core/domain/entities/entities.dart';
import 'package:equatable/equatable.dart';

/// Missing sections remain null, including when authorization changes.
class ProductDetailsEntity extends Equatable {
  final ProductIdentityEntity identity;
  final ProductSearchPermissionsEntity permissions;
  final ProductPricesEntity? prices;
  final ProductCostsEntity? costs;
  final ProductMarginsEntity? margins;
  final String? storageAreaAddress;
  final List<ProductPriceTypeEntity>? priceTypes;
  final List<ProductStockEntity>? stocks;
  final List<ProductAssociatedStockEntity>? stockByEnterpriseAssociateds;
  final List<ProductPurchaseEntity>? lastBuyEntrances;
  const ProductDetailsEntity({
    required this.identity,
    required this.permissions,
    this.prices,
    this.costs,
    this.margins,
    this.storageAreaAddress,
    this.priceTypes,
    this.stocks,
    this.stockByEnterpriseAssociateds,
    this.lastBuyEntrances,
  });
  @override
  List<Object?> get props => [
    identity,
    permissions,
    prices,
    costs,
    margins,
    storageAreaAddress,
    priceTypes,
    stocks,
    stockByEnterpriseAssociateds,
    lastBuyEntrances,
  ];
}
