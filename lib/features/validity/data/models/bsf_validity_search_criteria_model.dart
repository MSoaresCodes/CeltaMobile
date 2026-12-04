import 'package:celta_inventario/features/validity/domain/entities/entities.dart';

class BSFValiditySearchCriteriaModel extends BSFValiditySearchCriteriaEntity {
  BSFValiditySearchCriteriaModel({
    required super.enterpriseCode,
    super.productPackingCodes,
    super.initialValidityDate,
    super.finalValidityDate,
  });

  factory BSFValiditySearchCriteriaModel.fromJson(Map json) =>
      BSFValiditySearchCriteriaModel(
        enterpriseCode: json['enterpriseCode'] as int,
        productPackingCodes: (json['productPackingCodes'] as List?)
            ?.cast<int>(),
        initialValidityDate: json['initialValidityDate'] == null
            ? null
            : DateTime.parse(json['initialValidityDate'] as String),
        finalValidityDate: json['finalValidityDate'] == null
            ? null
            : DateTime.parse(json['finalValidityDate'] as String),
      );

  Map toJson() => {
    'enterpriseCode': enterpriseCode,
    if (productPackingCodes != null) 'productPackingCodes': productPackingCodes,
    if (initialValidityDate case final date?)
      'initialValidityDate': date.toIso8601String(),
    if (finalValidityDate case final date?)
      'finalValidityDate': date.toIso8601String(),
  };

  factory BSFValiditySearchCriteriaModel.fromEntity(
    BSFValiditySearchCriteriaEntity entity,
  ) => BSFValiditySearchCriteriaModel(
    enterpriseCode: entity.enterpriseCode,
    productPackingCodes: entity.productPackingCodes,
    initialValidityDate: entity.initialValidityDate,
    finalValidityDate: entity.finalValidityDate,
  );

  BSFValiditySearchCriteriaEntity toEntity() => BSFValiditySearchCriteriaEntity(
    enterpriseCode: enterpriseCode,
    productPackingCodes: productPackingCodes,
    initialValidityDate: initialValidityDate,
    finalValidityDate: finalValidityDate,
  );
}
