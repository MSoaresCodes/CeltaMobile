import 'package:celta_inventario/core/domain/entities/entities.dart';

class ProductIdentityModel extends ProductIdentityEntity {
  const ProductIdentityModel({
    required super.enterpriseCode,
    super.productCode,
    required super.productPackingCode,
  });
  factory ProductIdentityModel.fromEntity(ProductIdentityEntity value) =>
      ProductIdentityModel(
        enterpriseCode: value.enterpriseCode,
        productCode: value.productCode,
        productPackingCode: value.productPackingCode,
      );
  ProductIdentityEntity toEntity() => ProductIdentityEntity(
    enterpriseCode: enterpriseCode,
    productCode: productCode,
    productPackingCode: productPackingCode,
  );
  factory ProductIdentityModel.fromJson(Map json) => ProductIdentityModel(
    enterpriseCode: json['enterpriseCode'],
    productCode: json['productCode'],
    productPackingCode: json['productPackingCode'],
  );
  Map toJson() => {
    'enterpriseCode': enterpriseCode,
    'productCode': ?productCode,
    'productPackingCode': productPackingCode,
  };
}
