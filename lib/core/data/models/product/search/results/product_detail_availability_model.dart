import 'package:celta_inventario/core/domain/entities/entities.dart';

class ProductDetailAvailabilityModel extends ProductDetailAvailabilityEntity {
  const ProductDetailAvailabilityModel({
    required super.prices,
    required super.stocks,
    required super.addresses,
    required super.purchaseHistory,
    required super.costs,
    required super.margins,
  });
  factory ProductDetailAvailabilityModel.fromEntity(
    ProductDetailAvailabilityEntity value,
  ) => ProductDetailAvailabilityModel(
    prices: value.prices,
    stocks: value.stocks,
    addresses: value.addresses,
    purchaseHistory: value.purchaseHistory,
    costs: value.costs,
    margins: value.margins,
  );
  ProductDetailAvailabilityEntity toEntity() => ProductDetailAvailabilityEntity(
    prices: prices,
    stocks: stocks,
    addresses: addresses,
    purchaseHistory: purchaseHistory,
    costs: costs,
    margins: margins,
  );
  factory ProductDetailAvailabilityModel.fromJson(Map json) =>
      ProductDetailAvailabilityModel(
        prices: json['prices'] == true,
        stocks: json['stocks'] == true,
        addresses: json['addresses'] == true,
        purchaseHistory: json['purchaseHistory'] == true,
        costs: json['costs'] == true,
        margins: json['margins'] == true,
      );
  Map toJson() => {
    'prices': prices,
    'stocks': stocks,
    'addresses': addresses,
    'purchaseHistory': purchaseHistory,
    'costs': costs,
    'margins': margins,
  };
}
