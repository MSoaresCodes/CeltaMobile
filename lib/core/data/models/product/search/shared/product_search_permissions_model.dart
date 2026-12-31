import 'package:celta_inventario/core/domain/entities/entities.dart';

class ProductSearchPermissionsModel extends ProductSearchPermissionsEntity {
  const ProductSearchPermissionsModel({
    required super.canViewCosts,
    required super.canViewMargins,
    required super.canViewStocks,
    required super.canViewPurchaseHistory,
    required super.canViewAddresses,
    required super.canViewPrices,
  });
  factory ProductSearchPermissionsModel.fromEntity(
    ProductSearchPermissionsEntity value,
  ) => ProductSearchPermissionsModel(
    canViewCosts: value.canViewCosts,
    canViewMargins: value.canViewMargins,
    canViewStocks: value.canViewStocks,
    canViewPurchaseHistory: value.canViewPurchaseHistory,
    canViewAddresses: value.canViewAddresses,
    canViewPrices: value.canViewPrices,
  );
  ProductSearchPermissionsEntity toEntity() => ProductSearchPermissionsEntity(
    canViewCosts: canViewCosts,
    canViewMargins: canViewMargins,
    canViewStocks: canViewStocks,
    canViewPurchaseHistory: canViewPurchaseHistory,
    canViewAddresses: canViewAddresses,
    canViewPrices: canViewPrices,
  );
  factory ProductSearchPermissionsModel.fromJson(Map json) =>
      ProductSearchPermissionsModel(
        canViewCosts: json['canViewCosts'] == true,
        canViewMargins: json['canViewMargins'] == true,
        canViewStocks: json['canViewStocks'] == true,
        canViewPurchaseHistory: json['canViewPurchaseHistory'] == true,
        canViewAddresses: json['canViewAddresses'] == true,
        canViewPrices: json['canViewPrices'] == true,
      );
  Map toJson() => {
    'canViewCosts': canViewCosts,
    'canViewMargins': canViewMargins,
    'canViewStocks': canViewStocks,
    'canViewPurchaseHistory': canViewPurchaseHistory,
    'canViewAddresses': canViewAddresses,
    'canViewPrices': canViewPrices,
  };
}
