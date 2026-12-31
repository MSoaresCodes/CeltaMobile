import 'package:celta_inventario/core/domain/entities/entities.dart';

class ProductInventoryModel extends ProductInventoryEntity {
  const ProductInventoryModel({super.countedQuantity});

  factory ProductInventoryModel.fromEntity(ProductInventoryEntity value) =>
      ProductInventoryModel(countedQuantity: value.countedQuantity);

  ProductInventoryEntity toEntity() =>
      ProductInventoryEntity(countedQuantity: countedQuantity);

  factory ProductInventoryModel.fromJson(Map json) => ProductInventoryModel(
    countedQuantity: (json['countedQuantity'] as num?)?.toDouble(),
  );

  Map toJson() => {'countedQuantity': ?countedQuantity};
}
