import 'package:celta_inventario/core/domain/entities/entities.dart';

class ProductBuyRequestFilterModel extends ProductBuyRequestFilterEntity {
  const ProductBuyRequestFilterModel({
    required super.requestTypeCode,
    required super.supplierCode,
  });
  factory ProductBuyRequestFilterModel.fromEntity(
    ProductBuyRequestFilterEntity value,
  ) => ProductBuyRequestFilterModel(
    requestTypeCode: value.requestTypeCode,
    supplierCode: value.supplierCode,
  );
  ProductBuyRequestFilterEntity toEntity() => ProductBuyRequestFilterEntity(
    requestTypeCode: requestTypeCode,
    supplierCode: supplierCode,
  );
  factory ProductBuyRequestFilterModel.fromJson(Map json) =>
      ProductBuyRequestFilterModel(
        requestTypeCode: json['requestTypeCode'],
        supplierCode: json['supplierCode'],
      );
  Map toJson() => {
    'requestTypeCode': requestTypeCode,
    'supplierCode': supplierCode,
  };
}
