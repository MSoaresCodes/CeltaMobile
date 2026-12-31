import 'package:celta_inventario/core/domain/entities/entities.dart';

class ProductMarginsModel extends ProductMarginsEntity {
  const ProductMarginsModel({
    super.retailMargin,
    super.retailOfferMargin,
    super.retailMinimumMargin,
    super.wholeMargin,
    super.wholeOfferMargin,
    super.wholeMinimumMargin,
    super.eCommerceMargin,
    super.eCommerceOfferMargin,
    super.eCommerceMinimumMargin,
  });
  factory ProductMarginsModel.fromEntity(ProductMarginsEntity value) =>
      ProductMarginsModel(
        retailMargin: value.retailMargin,
        retailOfferMargin: value.retailOfferMargin,
        retailMinimumMargin: value.retailMinimumMargin,
        wholeMargin: value.wholeMargin,
        wholeOfferMargin: value.wholeOfferMargin,
        wholeMinimumMargin: value.wholeMinimumMargin,
        eCommerceMargin: value.eCommerceMargin,
        eCommerceOfferMargin: value.eCommerceOfferMargin,
        eCommerceMinimumMargin: value.eCommerceMinimumMargin,
      );
  ProductMarginsEntity toEntity() => ProductMarginsEntity(
    retailMargin: retailMargin,
    retailOfferMargin: retailOfferMargin,
    retailMinimumMargin: retailMinimumMargin,
    wholeMargin: wholeMargin,
    wholeOfferMargin: wholeOfferMargin,
    wholeMinimumMargin: wholeMinimumMargin,
    eCommerceMargin: eCommerceMargin,
    eCommerceOfferMargin: eCommerceOfferMargin,
    eCommerceMinimumMargin: eCommerceMinimumMargin,
  );
  factory ProductMarginsModel.fromJson(Map json) => ProductMarginsModel(
    retailMargin: (json['retailMargin'] as num?)?.toDouble(),
    retailOfferMargin: (json['retailOfferMargin'] as num?)?.toDouble(),
    retailMinimumMargin: (json['retailMinimumMargin'] as num?)?.toDouble(),
    wholeMargin: (json['wholeMargin'] as num?)?.toDouble(),
    wholeOfferMargin: (json['wholeOfferMargin'] as num?)?.toDouble(),
    wholeMinimumMargin: (json['wholeMinimumMargin'] as num?)?.toDouble(),
    eCommerceMargin: (json['eCommerceMargin'] as num?)?.toDouble(),
    eCommerceOfferMargin: (json['eCommerceOfferMargin'] as num?)?.toDouble(),
    eCommerceMinimumMargin: (json['eCommerceMinimumMargin'] as num?)
        ?.toDouble(),
  );
  Map toJson() => {
    'retailMargin': ?retailMargin,
    'retailOfferMargin': ?retailOfferMargin,
    'retailMinimumMargin': ?retailMinimumMargin,
    'wholeMargin': ?wholeMargin,
    'wholeOfferMargin': ?wholeOfferMargin,
    'wholeMinimumMargin': ?wholeMinimumMargin,
    'eCommerceMargin': ?eCommerceMargin,
    'eCommerceOfferMargin': ?eCommerceOfferMargin,
    'eCommerceMinimumMargin': ?eCommerceMinimumMargin,
  };
}
