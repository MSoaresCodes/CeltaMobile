import 'package:celta_inventario/core/domain/entities/entities.dart';

class ProductInventoryFilterModel extends ProductInventoryFilterEntity {
  const ProductInventoryFilterModel({
    required super.processCode,
    required super.countingCode,
  });
  factory ProductInventoryFilterModel.fromEntity(
    ProductInventoryFilterEntity value,
  ) => ProductInventoryFilterModel(
    processCode: value.processCode,
    countingCode: value.countingCode,
  );
  ProductInventoryFilterEntity toEntity() => ProductInventoryFilterEntity(
    processCode: processCode,
    countingCode: countingCode,
  );
  factory ProductInventoryFilterModel.fromJson(Map json) =>
      ProductInventoryFilterModel(
        processCode: json['processCode'],
        countingCode: json['countingCode'],
      );
  Map toJson() => {'processCode': processCode, 'countingCode': countingCode};
}
