import 'package:celta_inventario/core/domain/entities/entities.dart';

class ProductPurchaseModel extends ProductPurchaseEntity {
  const ProductPurchaseModel({
    required super.code,
    required super.number,
    required super.entranceDate,
    required super.supplier,
    required super.fiscalCode,
    required super.packing,
    required super.quantity,
  });
  factory ProductPurchaseModel.fromEntity(ProductPurchaseEntity value) =>
      ProductPurchaseModel(
        code: value.code,
        number: value.number,
        entranceDate: value.entranceDate,
        supplier: value.supplier,
        fiscalCode: value.fiscalCode,
        packing: value.packing,
        quantity: value.quantity,
      );
  ProductPurchaseEntity toEntity() => ProductPurchaseEntity(
    code: code,
    number: number,
    entranceDate: entranceDate,
    supplier: supplier,
    fiscalCode: fiscalCode,
    packing: packing,
    quantity: quantity,
  );
  factory ProductPurchaseModel.fromJson(Map json) => ProductPurchaseModel(
    code: json['code'],
    number: json['number'],
    entranceDate: DateTime.parse(json['entranceDate']),
    supplier: json['supplier'],
    fiscalCode: json['fiscalCode'],
    packing: json['packing'],
    quantity: (json['quantity'] as num).toDouble(),
  );
  Map toJson() => {
    'code': code,
    'number': number,
    'entranceDate': entranceDate.toIso8601String(),
    'supplier': supplier,
    'fiscalCode': fiscalCode,
    'packing': packing,
    'quantity': quantity,
  };
}
