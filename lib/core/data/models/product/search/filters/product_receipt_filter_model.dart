import 'package:celta_inventario/core/domain/entities/entities.dart';

class ProductReceiptFilterModel extends ProductReceiptFilterEntity {
  const ProductReceiptFilterModel({required super.documentCode});

  factory ProductReceiptFilterModel.fromEntity(
    ProductReceiptFilterEntity value,
  ) => ProductReceiptFilterModel(documentCode: value.documentCode);

  ProductReceiptFilterEntity toEntity() =>
      ProductReceiptFilterEntity(documentCode: documentCode);

  factory ProductReceiptFilterModel.fromJson(Map json) =>
      ProductReceiptFilterModel(documentCode: json['documentCode']);

  Map toJson() => {'documentCode': documentCode};
}
