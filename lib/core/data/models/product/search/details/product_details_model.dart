import 'package:celta_inventario/core/data/models/models.dart';
import 'package:celta_inventario/core/domain/entities/entities.dart';

class ProductDetailsModel extends ProductDetailsEntity {
  const ProductDetailsModel({
    required super.identity,
    required super.permissions,
    super.prices,
    super.costs,
    super.margins,
    super.storageAreaAddress,
    super.priceTypes,
    super.stocks,
    super.stockByEnterpriseAssociateds,
    super.lastBuyEntrances,
  });
  factory ProductDetailsModel.fromEntity(ProductDetailsEntity value) =>
      ProductDetailsModel(
        identity: value.identity,
        permissions: value.permissions,
        prices: value.prices,
        costs: value.costs,
        margins: value.margins,
        storageAreaAddress: value.storageAreaAddress,
        priceTypes: value.priceTypes,
        stocks: value.stocks,
        stockByEnterpriseAssociateds: value.stockByEnterpriseAssociateds,
        lastBuyEntrances: value.lastBuyEntrances,
      );
  ProductDetailsEntity toEntity() => ProductDetailsEntity(
    identity: identity,
    permissions: permissions,
    prices: prices,
    costs: costs,
    margins: margins,
    storageAreaAddress: storageAreaAddress,
    priceTypes: priceTypes,
    stocks: stocks,
    stockByEnterpriseAssociateds: stockByEnterpriseAssociateds,
    lastBuyEntrances: lastBuyEntrances,
  );

  factory ProductDetailsModel.fromJson(Map json) => ProductDetailsModel(
    identity: ProductIdentityModel.fromJson(json).toEntity(),
    permissions: ProductSearchPermissionsModel.fromJson(
      json['permissions'] ?? const {},
    ).toEntity(),
    prices: json['prices'] == null
        ? null
        : ProductPricesModel.fromJson(json['prices']).toEntity(),
    costs: json['costs'] == null
        ? null
        : ProductCostsModel.fromJson(json['costs']).toEntity(),
    margins: json['margins'] == null
        ? null
        : ProductMarginsModel.fromJson(json['margins']).toEntity(),
    storageAreaAddress: json['storageAreaAddress'],
    priceTypes: (json['priceTypes'] as List?)
        ?.map((row) => ProductPriceTypeModel.fromJson(row as Map).toEntity())
        .toList(growable: false),
    stocks: (json['stocks'] as List?)
        ?.map((row) => ProductStockModel.fromJson(row as Map).toEntity())
        .toList(growable: false),
    stockByEnterpriseAssociateds:
        (json['stockByEnterpriseAssociateds'] as List?)
            ?.map(
              (row) =>
                  ProductAssociatedStockModel.fromJson(row as Map).toEntity(),
            )
            .toList(growable: false),
    lastBuyEntrances: (json['lastBuyEntrances'] as List?)
        ?.map((row) => ProductPurchaseModel.fromJson(row as Map).toEntity())
        .toList(growable: false),
  );

  Map toJson() => {
    ...ProductIdentityModel.fromEntity(identity).toJson(),
    'permissions': ProductSearchPermissionsModel.fromEntity(
      permissions,
    ).toJson(),
    if (prices != null)
      'prices': ProductPricesModel.fromEntity(prices!).toJson(),
    if (costs != null) 'costs': ProductCostsModel.fromEntity(costs!).toJson(),
    if (margins != null)
      'margins': ProductMarginsModel.fromEntity(margins!).toJson(),
    'storageAreaAddress': ?storageAreaAddress,
    'priceTypes': ?priceTypes
        ?.map((item) => ProductPriceTypeModel.fromEntity(item).toJson())
        .toList(),
    'stocks': ?stocks
        ?.map((item) => ProductStockModel.fromEntity(item).toJson())
        .toList(),
    'stockByEnterpriseAssociateds': ?stockByEnterpriseAssociateds
        ?.map((item) => ProductAssociatedStockModel.fromEntity(item).toJson())
        .toList(),
    'lastBuyEntrances': ?lastBuyEntrances
        ?.map((item) => ProductPurchaseModel.fromEntity(item).toJson())
        .toList(),
  };
}
