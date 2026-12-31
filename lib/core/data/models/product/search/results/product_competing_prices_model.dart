import 'package:celta_inventario/core/domain/entities/entities.dart';

class ProductCompetingPricesModel extends ProductCompetingPricesEntity {
  const ProductCompetingPricesModel({
    required super.researchOfPriceCode,
    required super.concurrentCode,
    super.priceRetail,
    super.offerRetail,
    super.priceWhole,
    super.offerWhole,
    super.priceECommerce,
    super.offerECommerce,
  });
  factory ProductCompetingPricesModel.fromEntity(
    ProductCompetingPricesEntity value,
  ) => ProductCompetingPricesModel(
    researchOfPriceCode: value.researchOfPriceCode,
    concurrentCode: value.concurrentCode,
    priceRetail: value.priceRetail,
    offerRetail: value.offerRetail,
    priceWhole: value.priceWhole,
    offerWhole: value.offerWhole,
    priceECommerce: value.priceECommerce,
    offerECommerce: value.offerECommerce,
  );
  ProductCompetingPricesEntity toEntity() => ProductCompetingPricesEntity(
    researchOfPriceCode: researchOfPriceCode,
    concurrentCode: concurrentCode,
    priceRetail: priceRetail,
    offerRetail: offerRetail,
    priceWhole: priceWhole,
    offerWhole: offerWhole,
    priceECommerce: priceECommerce,
    offerECommerce: offerECommerce,
  );
  factory ProductCompetingPricesModel.fromJson(Map json) =>
      ProductCompetingPricesModel(
        researchOfPriceCode: json['researchOfPriceCode'],
        concurrentCode: json['concurrentCode'],
        priceRetail: (json['priceRetail'] as num?)?.toDouble(),
        offerRetail: (json['offerRetail'] as num?)?.toDouble(),
        priceWhole: (json['priceWhole'] as num?)?.toDouble(),
        offerWhole: (json['offerWhole'] as num?)?.toDouble(),
        priceECommerce: (json['priceECommerce'] as num?)?.toDouble(),
        offerECommerce: (json['offerECommerce'] as num?)?.toDouble(),
      );
  Map toJson() => {
    'researchOfPriceCode': researchOfPriceCode,
    'concurrentCode': concurrentCode,
    'priceRetail': ?priceRetail,
    'offerRetail': ?offerRetail,
    'priceWhole': ?priceWhole,
    'offerWhole': ?offerWhole,
    'priceECommerce': ?priceECommerce,
    'offerECommerce': ?offerECommerce,
  };
}
