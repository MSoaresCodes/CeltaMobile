import 'package:celta_inventario/features/validity/data/models/models.dart';
import 'package:celta_inventario/features/validity/domain/entities/entities.dart';

class BSFValidityRecordModel extends BSFValidityRecordEntity {
  const BSFValidityRecordModel({
    required super.code,
    required super.enterpriseCode,
    required super.productCode,
    required super.productPackingCode,
    required super.validityDate,
    required super.quantity,
    super.observations,
    required super.updateDate,
    required super.userCode,
    required super.product,
    required super.plu,
  });

  factory BSFValidityRecordModel.fromJson(Map json) => BSFValidityRecordModel(
    code: json['code'] as int,
    enterpriseCode: json['enterpriseCode'] as int,
    plu: json['plu'] as String,
    productCode: json['productCode'] as int,
    productPackingCode: json['productPackingCode'] as int,
    validityDate: DateTime.parse(json['validityDate'] as String),
    quantity: (json['quantity'] as num).toDouble(),
    observations: json['observations'] as String?,
    updateDate: DateTime.parse(json['updateDate'] as String),
    userCode: json['userCode'] as int,
    product: BSFValidityProductModel.fromJson(json['product'] as Map),
  );

  Map toJson() => {
    'code': code,
    'enterpriseCode': enterpriseCode,
    'productCode': productCode,
    'productPackingCode': productPackingCode,
    'validityDate': validityDate.toIso8601String(),
    'quantity': quantity,
    'observations': ?observations,
    'updateDate': updateDate.toIso8601String(),
    'userCode': userCode,
    'plu': plu,
    'product': BSFValidityProductModel.fromEntity(product).toJson(),
  };

  factory BSFValidityRecordModel.fromEntity(BSFValidityRecordEntity entity) =>
      BSFValidityRecordModel(
        code: entity.code,
        enterpriseCode: entity.enterpriseCode,
        productCode: entity.productCode,
        productPackingCode: entity.productPackingCode,
        validityDate: entity.validityDate,
        quantity: entity.quantity,
        observations: entity.observations,
        updateDate: entity.updateDate,
        userCode: entity.userCode,
        plu: entity.plu,
        product: BSFValidityProductModel.fromEntity(entity.product),
      );

  BSFValidityRecordEntity toEntity() => BSFValidityRecordEntity(
    code: code,
    enterpriseCode: enterpriseCode,
    productCode: productCode,
    productPackingCode: productPackingCode,
    validityDate: validityDate,
    quantity: quantity,
    observations: observations,
    updateDate: updateDate,
    userCode: userCode,
    plu: plu,
    product: switch (product) {
      BSFValidityProductModel model => model.toEntity(),
      final entity => entity,
    },
  );
}
