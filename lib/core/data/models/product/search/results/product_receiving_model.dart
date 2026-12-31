import 'package:celta_inventario/core/domain/entities/entities.dart';

class ProductReceivingModel extends ProductReceivingEntity {
  const ProductReceivingModel({
    super.formattedProduct,
    super.xmlReference,
    super.expirationDate,
    super.quantity,
  });
  factory ProductReceivingModel.fromEntity(ProductReceivingEntity value) =>
      ProductReceivingModel(
        formattedProduct: value.formattedProduct,
        xmlReference: value.xmlReference,
        expirationDate: value.expirationDate,
        quantity: value.quantity,
      );
  ProductReceivingEntity toEntity() => ProductReceivingEntity(
    formattedProduct: formattedProduct,
    xmlReference: xmlReference,
    expirationDate: expirationDate,
    quantity: quantity,
  );
  factory ProductReceivingModel.fromJson(Map json) => ProductReceivingModel(
    formattedProduct: json['formattedProduct'],
    xmlReference: json['xmlReference'],
    expirationDate: json['expirationDate'] == null
        ? null
        : DateTime.parse(json['expirationDate']),
    quantity: (json['quantity'] as num?)?.toDouble(),
  );
  Map toJson() => {
    'formattedProduct': ?formattedProduct,
    'xmlReference': ?xmlReference,
    'expirationDate': ?expirationDate?.toIso8601String(),
    'quantity': ?quantity,
  };
}
