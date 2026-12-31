import 'package:celta_inventario/core/domain/entities/entities.dart';

class ProductStockModel extends ProductStockEntity {
  const ProductStockModel({
    required super.enterpriseCode,
    required super.enterprise,
    required super.stockName,
    required super.stockQuantity,
  });
  factory ProductStockModel.fromEntity(ProductStockEntity value) =>
      ProductStockModel(
        enterpriseCode: value.enterpriseCode,
        enterprise: value.enterprise,
        stockName: value.stockName,
        stockQuantity: value.stockQuantity,
      );
  ProductStockEntity toEntity() => ProductStockEntity(
    enterpriseCode: enterpriseCode,
    enterprise: enterprise,
    stockName: stockName,
    stockQuantity: stockQuantity,
  );
  factory ProductStockModel.fromJson(Map json) => ProductStockModel(
    enterpriseCode: json['enterpriseCode'],
    enterprise: json['enterprise'],
    stockName: json['stockName'],
    stockQuantity: (json['stockQuantity'] as num).toDouble(),
  );
  Map toJson() => {
    'enterpriseCode': enterpriseCode,
    'enterprise': enterprise,
    'stockName': stockName,
    'stockQuantity': stockQuantity,
  };
}
