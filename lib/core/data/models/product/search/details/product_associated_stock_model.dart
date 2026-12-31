import 'package:celta_inventario/core/domain/entities/entities.dart';

class ProductAssociatedStockModel extends ProductAssociatedStockEntity {
  const ProductAssociatedStockModel({
    required super.enterprise,
    required super.stockBalanceForSale,
    super.storageAreaAddress,
  });
  factory ProductAssociatedStockModel.fromEntity(
    ProductAssociatedStockEntity value,
  ) => ProductAssociatedStockModel(
    enterprise: value.enterprise,
    stockBalanceForSale: value.stockBalanceForSale,
    storageAreaAddress: value.storageAreaAddress,
  );
  ProductAssociatedStockEntity toEntity() => ProductAssociatedStockEntity(
    enterprise: enterprise,
    stockBalanceForSale: stockBalanceForSale,
    storageAreaAddress: storageAreaAddress,
  );
  factory ProductAssociatedStockModel.fromJson(Map json) =>
      ProductAssociatedStockModel(
        enterprise: json['enterprise'],
        stockBalanceForSale: (json['stockBalanceForSale'] as num).toDouble(),
        storageAreaAddress: (json['storageAreaAddress'] as List?)
            ?.cast<String>()
            .toList(growable: false),
      );
  Map toJson() => {
    'enterprise': enterprise,
    'stockBalanceForSale': stockBalanceForSale,
    'storageAreaAddress': ?storageAreaAddress,
  };
}
