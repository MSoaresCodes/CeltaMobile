import 'package:celta_inventario/core/domain/entities/entities.dart';

class ProductCompetingPriceFilterModel
    extends ProductCompetingPriceFilterEntity {
  const ProductCompetingPriceFilterModel({
    required super.researchOfPriceCode,
    required super.concurrentCode,
    required super.onlyAssociated,
    required super.informedPrices,
  });
  factory ProductCompetingPriceFilterModel.fromEntity(
    ProductCompetingPriceFilterEntity value,
  ) => ProductCompetingPriceFilterModel(
    researchOfPriceCode: value.researchOfPriceCode,
    concurrentCode: value.concurrentCode,
    onlyAssociated: value.onlyAssociated,
    informedPrices: value.informedPrices,
  );
  ProductCompetingPriceFilterEntity toEntity() =>
      ProductCompetingPriceFilterEntity(
        researchOfPriceCode: researchOfPriceCode,
        concurrentCode: concurrentCode,
        onlyAssociated: onlyAssociated,
        informedPrices: informedPrices,
      );
  factory ProductCompetingPriceFilterModel.fromJson(Map json) =>
      ProductCompetingPriceFilterModel(
        researchOfPriceCode: json['researchOfPriceCode'],
        concurrentCode: json['concurrentCode'],
        onlyAssociated: json['onlyAssociated'],
        informedPrices: SearchProductCompetingPriceType.values.firstWhere(
          (type) => type.code == json['informedPrices'],
        ),
      );
  Map toJson() => {
    'researchOfPriceCode': researchOfPriceCode,
    'concurrentCode': concurrentCode,
    'onlyAssociated': onlyAssociated,
    'informedPrices': informedPrices.code,
  };
}
